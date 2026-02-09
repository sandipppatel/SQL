
CREATE PROCEDURE  [Usp_SC_GetAll_ClientRejectionMaster]
	-- =============================================
	-- Author		: HARESH KYADA
	-- Create date	: 20 OCT 2022
	-- Description	: Get All Rejection reason for client
-- =============================================
@ClientStatusMasterId INT = 0 
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		
		SELECT ClientRejectionID
			,RejectionText
			,ClientStatusMasterId
		FROM ClientRejectionMaster WITH(NOLOCK)
		WHERE ((@ClientStatusMasterId=0 AND 1=1) OR(@ClientStatusMasterId>0 AND ClientStatusMasterId=@ClientStatusMasterId))
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

