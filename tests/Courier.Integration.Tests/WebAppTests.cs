using Microsoft.AspNetCore.Mvc.Testing;

namespace Courier.Integration.Tests;

public class WebAppTests
{
    [Theory]
    [InlineData("/", "text/html")]
    [InlineData("/missing", "application/problem+json")]
    public async Task Returns_expected_content(string url, string type)
    {
        await using var app = new WebApplicationFactory<Program>();
        var response = await app.CreateClient().GetAsync(url);

        Assert.Equal(type, response.Content.Headers.ContentType?.MediaType);
    }
}
