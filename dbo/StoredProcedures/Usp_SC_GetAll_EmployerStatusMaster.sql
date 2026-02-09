
CREATE PROCEDURE [Usp_SC_GetAll_EmployerStatusMaster]
-- =============================================
-- Author		: Haresh Kyada		
-- Create date	: 03 NOV 2022
-- Description	: Get all client account status master to active/suspended and deactivate(client detail page in Talent Arbor)
-- =============================================
AS
    BEGIN         
		BEGIN TRY
	    SET NOCOUNT ON;
         SELECT EmployerStatusID
			,EmployerStatusText
         FROM EmployerStatusMaster WITH (NOLOCK)
         SET NOCOUNT OFF;
	END TRY
	BEGIN CATCH
	    EXEC uspErrorHandling
	END CATCH
END;

GO

