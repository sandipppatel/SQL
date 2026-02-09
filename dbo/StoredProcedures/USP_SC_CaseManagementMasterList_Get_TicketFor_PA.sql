/*
-- =============================================
	--Author		: Prem
	--Created On	: 6/09/2025
	-- Description	: Get Ticket for id (Client Request)
	--Parameters	:EXEC USP_SC_CaseManagementMasterList_Get_TicketFor_PA 4;
	-- =============================================
*/

CREATE PROCEDURE [dbo].[USP_SC_CaseManagementMasterList_Get_TicketFor_PA]
	@ClientID INT = 4
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		--1. Ticket for
		SELECT MasterListID as TicketForIds, Value As TicketForValue FROM CaseManagementMasterList WITH (NOLOCK)
		WHERE Name = 'Entity' and ClientID = @ClientID and  CaseManagementTicketCategoryMasterID = 1

	END TRY
    BEGIN CATCH
		DECLARE @error INT, @message VARCHAR(4000);
		SELECT @error = ERROR_NUMBER(), @message = ERROR_MESSAGE();
 
		INSERT INTO [ErrorLog]
			   ([FileName]
			   ,[DateTime]
			   ,[ErrorMessage]
			   ,[UserID]
			   ,[ErrorType]
			   ,[TargetSite]
			   ,[LineNumber]
			   ,[MethodName]
			   ,[ProjectType])
		 VALUES
			   (ERROR_PROCEDURE()
			   ,GETDATE()
			   ,@message
			   ,null
			   ,@error
			   ,null
			   ,ERROR_LINE()
			   ,null
			   ,'SQL')
		RAISERROR ('USP_SC_CaseManagementMasterList_Get_TicketFor_PA: %d: %s', 16, 1, @error, @message);
	END CATCH
END

GO

