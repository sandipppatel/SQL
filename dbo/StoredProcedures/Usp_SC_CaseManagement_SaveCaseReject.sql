

/****** Object:  StoredProcedure [dbo].[SaveCaseReject]    Script Date: 9/23/2020 11:32:45 PM ******/
--SET ANSI_NULLS ON
--GO
--SET QUOTED_IDENTIFIER ON
--GO
--ALTER PROC [dbo].[SaveCaseReject]
--	@RequestID INT = 0,
--	@CreatedBy int,
--	@Reason nvarchar(max),
--	@Other nvarchar(max)
--AS
--BEGIN
--	BEGIN TRAN
--	BEGIN TRY
--		SET NOCOUNT ON;
		
--		INSERT INTO [RequestReject] (RequestID, Reason, ReasonOther, CreatedBy, CreatedOn)
--			VALUES (@RequestID, @Reason, @Other, @CreatedBy, GETDATE())
		
--		SELECT @@IDENTITY

--		COMMIT TRAN
--	END TRY
--    BEGIN CATCH
--		ROLLBACK TRAN
--		DECLARE @error INT, @message VARCHAR(4000);
--		SELECT @error = ERROR_NUMBER(), @message = ERROR_MESSAGE();

--		INSERT INTO [CaseManagementErrorLog]
--			   ([FileName]
--			   ,[DateTime]
--			   ,[ErrorMessage]
--			   ,[UserID]
--			   ,[ErrorType]
--			   ,[TargetSite]
--			   ,[LineNumber]
--			   ,[MethodName]
--			   ,[ProjectType])
--		 VALUES
--			   (ERROR_PROCEDURE()
--			   ,GETDATE()
--			   ,@message
--			   ,null
--			   ,@error
--			   ,null
--			   ,ERROR_LINE()
--			   ,null
--			   ,'SQL')

--		RAISERROR ('SaveCaseReject: %d: %s', 16, 1, @error, @message);

--	END CATCH

--END

CREATE PROCEDURE [dbo].[Usp_SC_CaseManagement_SaveCaseReject]
-- ================================================================================================          
-- Author  :         
-- Created on :           
-- Description : Save Case Reject     
-- Parameters : EXEC [Usp_SC_CaseManagement_SaveCaseReject]    
        
-- Update History :-        
 -- Updated By: Hrishikesh Nangare        
 -- Updated On: 28/06/2025       
 -- Description: added @ReasonText parameter.      
 
 -- Updated By: Hrishikesh Nangare          
 -- Updated On: 21/07/2025             
 -- Description: added parameter @ClientName.
-- ================================================================================================= 
@ClientName VARCHAR(200) = NULL,
@RequestID INT = 0,
@CreatedByID INT,
@ReasonID INT,
@Other NVARCHAR(MAX)
AS
BEGIN
	BEGIN TRAN
	BEGIN TRY
		SET NOCOUNT ON;
		
		DECLARE @ParentClientID INT;
		DECLARE @ClientID INT;
		DECLARE @StatusID INT;
		DECLARE @ReasonText NVARCHAR(MAX)

		SELECT @ClientID = ClientID	
		FROM [CaseManagementRequest] 
		INNER JOIN [CaseManagementRequestType] 
		ON [CaseManagementRequestType].RequestTypeID = [CaseManagementRequest].RequestTypeID
		WHERE [CaseManagementRequest].RequestID = @RequestID

		SELECT @ParentClientID = ParentClientID 
		FROM CaseManagementClient WITH(NOLOCK)
		Where ClientID = @ClientID

		SELECT @StatusID = KeyValue 
		FROM AppConfig WITH(NOLOCK)   
		WHERE KeyText = @ClientName + 'CM.Status.Reject-Closed'
		AND ClientID = @ParentClientID;

		SELECT @ReasonText = Value 
		FROM CaseManagementMasterList WITH(NOLOCK)
		WHERE MasterListID = @ReasonID
			
		UPDATE [CaseManagementRequest] SET 
			RejectedBy = @CreatedByID, 
			StatusID = @StatusID,
			RejectedOn = GETDATE()
			WHERE [RequestID] = @RequestID

		INSERT INTO [CaseManagementRequestStatusHistory] (
			RequestID,
			StatusID,
			CreatedBy, 
			CreatedOn
		) 
		VALUES (
			@RequestID, 
			@StatusID, 
			@CreatedByID, 
			GETDATE()
		)

		INSERT INTO [CaseManagementRequestReject] (RequestID, Reason, ReasonOther, CreatedBy, CreatedOn)
			VALUES (@RequestID, @ReasonText, @Other, @CreatedByID, GETDATE())
		
		SELECT @@IDENTITY

		COMMIT TRAN
	END TRY
    BEGIN CATCH
		ROLLBACK TRAN
		EXEC uspErrorHandling
	END CATCH

END

GO

