
CREATE PROCEDURE  [Usp_SC_GetAll_ClientStatusMaster]
-- =============================================
-- Author		: Haresh Kyada		
-- Create date	: 20 OCT 2022
-- Description	: Get all client status master to approve/reject employer (client detail page in Talent Arbor)
-- =============================================
AS
    BEGIN         
		BEGIN TRY
	    SET NOCOUNT ON;
         SELECT ClientStatusMasterId,
                ClientStatusMasterText
         FROM ClientStatusMaster WITH (NOLOCK)
         SET NOCOUNT OFF;
	END TRY
	BEGIN CATCH
	    EXEC uspErrorHandling
	END CATCH
END;

GO

