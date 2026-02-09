/*
-- =============================================
	--Author		: Prem
	--Created On	: 6/09/2025
	-- Description	: Get Request  id (Timesheet Error, Client Communication)
	--Parameters	: EXEC USP_SC_CaseManagementMasterList_Get_RequestType_PA 4;
	-- =============================================
*/

CREATE PROCEDURE [dbo].[USP_SC_CaseManagementMasterList_Get_RequestType_PA]
	@ClientID INT = 4,
	@EntityID INT = 227
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		

		SELECT RequestTypeID, Name FROM CaseManagementRequestType WITH (NOLOCK)
		WHERE ClientID =@ClientID and IsActive = 1 AND EntityID = @EntityId
		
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
		RAISERROR ('USP_SC_CaseManagementMasterList_Get_RequestType_PA: %d: %s', 16, 1, @error, @message);
	END CATCH
END

GO

