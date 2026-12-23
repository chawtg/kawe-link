using Courier.Domain;

namespace Courier.Domain.Tests;

public class ArchitectureTests
{
    public void Domain_does_not_depend_on_outer_layers()
    {
        var references = typeof(DomainAssembly).Assembly.GetReferencedAssemblies().Select(a => a.Name);
        Assert.DoesNotContain("Courier.Infrastructure", references);
        Assert.DoesNotContain("Courier.Application", references);
    }
}
