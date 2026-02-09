
CREATE PROCEDURE[Usp_SC_GetEmailDomain]
-- ==========================================================================
-- Desc:      Get Email Domain
-- Auth:      vishakha thorave
-- Date:      18 Feb 2022
-- EXEC       Usp_SC_GetEmailDomain 11
-- ==========================================================================
@tenantMasterid INT = 0
AS
    BEGIN
        SET NOCOUNT ON;
        BEGIN TRY
       BEGIN

	    select Value from [dbo].[TenantDetailTypeTxn]
                   where tenantmasterid = @tenantMasterid AND TenantDetailTypeId = 15;
        
         END;    
        END TRY
        BEGIN CATCH
            EXEC dbo.Usperrorhandling;
        END CATCH;

        SET NOCOUNT OFF;
    END;

GO

