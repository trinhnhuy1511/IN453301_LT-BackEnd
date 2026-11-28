using Npgsql;

var builder = WebApplication.CreateBuilder(args);

var connStr = builder.Configuration.GetConnectionString("EduHub")
    ?? throw new InvalidOperationException("Thiếu ConnectionStrings:EduHub trong appsettings.json");
builder.Services.AddSingleton(NpgsqlDataSource.Create(connStr));

var app = builder.Build();

// Tạo phản hồi lỗi theo Problem Details (RFC 9457)
static IResult Problem(HttpContext ctx, int status, string title, string detail, string typeSlug) =>
    Results.Problem(
        type: $"https://eduhub.example.com/problems/{typeSlug}",
        title: title,
        detail: detail,
        statusCode: status,
        instance: ctx.Request.Path);

static async Task<bool> Exists(NpgsqlConnection conn, string sql, int id)
{
    await using var cmd = new NpgsqlCommand(sql, conn);
    cmd.Parameters.AddWithValue("id", id);
    return await cmd.ExecuteScalarAsync() is not null;
}

// 1) GET: danh sách đăng ký của một khoá học
app.MapGet("/api/v1/courses/{courseId:int}/registrations",
    async (int courseId, HttpContext ctx, NpgsqlDataSource db) =>
    {
        await using var conn = await db.OpenConnectionAsync();

        if (!await Exists(conn, "SELECT 1 FROM courses WHERE id = @id", courseId))
            return Problem(ctx, 404, "Course not found", $"Không tìm thấy khoá học {courseId}.", "course-not-found");

        // Tham số hoá (@courseId), không nối chuỗi vào câu SQL
        await using var cmd = new NpgsqlCommand(
            "SELECT id, member_id, course_id, status FROM registrations WHERE course_id = @courseId ORDER BY id", conn);
        cmd.Parameters.AddWithValue("courseId", courseId);

        var list = new List<object>();
        await using var reader = await cmd.ExecuteReaderAsync();
        while (await reader.ReadAsync())
        {
            list.Add(new
            {
                id = reader.GetInt32(0),
                memberId = reader.GetInt32(1),
                courseId = reader.GetInt32(2),
                status = reader.GetString(3)
            });
        }
        return Results.Ok(list);
    });

// 2) POST: tạo đăng ký
app.MapPost("/api/v1/courses/{courseId:int}/registrations",
    async (int courseId, CreateRegistrationRequest body, HttpContext ctx, NpgsqlDataSource db) =>
    {
        if (body.MemberId is null)
            return Problem(ctx, 400, "Invalid request", "Thiếu trường memberId.", "invalid-request");

        await using var conn = await db.OpenConnectionAsync();

        if (!await Exists(conn, "SELECT 1 FROM courses WHERE id = @id", courseId))
            return Problem(ctx, 404, "Course not found", $"Không tìm thấy khoá học {courseId}.", "course-not-found");
        if (!await Exists(conn, "SELECT 1 FROM members WHERE id = @id", body.MemberId.Value))
            return Problem(ctx, 404, "Member not found", $"Không tìm thấy thành viên {body.MemberId}.", "member-not-found");

        try
        {
            await using var cmd = new NpgsqlCommand(
                "INSERT INTO registrations (member_id, course_id) VALUES (@memberId, @courseId) RETURNING id, status", conn);
            cmd.Parameters.AddWithValue("memberId", body.MemberId.Value);
            cmd.Parameters.AddWithValue("courseId", courseId);

            await using var reader = await cmd.ExecuteReaderAsync();
            await reader.ReadAsync();
            var id = reader.GetInt32(0);
            var status = reader.GetString(1);

            return Results.Created($"/api/v1/courses/{courseId}/registrations/{id}",
                new { id, memberId = body.MemberId.Value, courseId, status });
        }
        catch (PostgresException ex) when (ex.SqlState == PostgresErrorCodes.UniqueViolation)
        {
            return Problem(ctx, 409, "Duplicate registration",
                $"Thành viên {body.MemberId} đã đăng ký khoá học {courseId}. Mỗi thành viên chỉ được đăng ký một khoá học một lần.",
                "duplicate-registration");
        }
    });

// 3) PATCH: xác nhận hoặc huỷ đăng ký (đổi status)
app.MapPatch("/api/v1/courses/{courseId:int}/registrations/{registrationId:int}",
    async (int courseId, int registrationId, UpdateStatusRequest body, HttpContext ctx, NpgsqlDataSource db) =>
    {
        if (body.Status is not ("confirmed" or "cancelled"))
            return Problem(ctx, 400, "Invalid status", "status chỉ nhận 'confirmed' hoặc 'cancelled'.", "invalid-status");

        await using var conn = await db.OpenConnectionAsync();

        string? current = null;
        int memberId = 0;
        await using (var sel = new NpgsqlCommand(
            "SELECT status, member_id FROM registrations WHERE id = @id AND course_id = @courseId", conn))
        {
            sel.Parameters.AddWithValue("id", registrationId);
            sel.Parameters.AddWithValue("courseId", courseId);
            await using var r = await sel.ExecuteReaderAsync();
            if (await r.ReadAsync())
            {
                current = r.GetString(0);
                memberId = r.GetInt32(1);
            }
        }

        if (current is null)
            return Problem(ctx, 404, "Registration not found",
                $"Không tìm thấy phiếu đăng ký {registrationId} của khoá học {courseId}.", "registration-not-found");

        if (current == "cancelled")
            return Problem(ctx, 409, "Invalid status transition",
                "Phiếu đăng ký đã bị huỷ, không thể thay đổi trạng thái.", "invalid-status-transition");

        await using var upd = new NpgsqlCommand("UPDATE registrations SET status = @status WHERE id = @id", conn);
        upd.Parameters.AddWithValue("status", body.Status);
        upd.Parameters.AddWithValue("id", registrationId);
        await upd.ExecuteNonQueryAsync();

        return Results.Ok(new { id = registrationId, memberId, courseId, status = body.Status });
    });

app.Run();

record CreateRegistrationRequest(int? MemberId);
record UpdateStatusRequest(string? Status);