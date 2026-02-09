/****** Object:  StoredProcedure [dbo].[NotUsed_SaveCaseReject]    Script Date: 9/23/2020 11:32:45 PM ******/
--SET ANSI_NULLS ON
--GO
--SET QUOTED_IDENTIFIER ON
--GO
--ALTER PROC [dbo].[NotUsed_SaveCaseReject]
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

--		INSERT INTO [ErrorLog]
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

--		RAISERROR ('NotUsed_SaveCaseReject: %d: %s', 16, 1, @error, @message);

--	END CATCH

--END

CREATE PROCEDURE [dbo].[NotUsed_SaveCaseReject]
	@RequestID INT = 0,
	@CreatedBy int,
	@Reason nvarchar(max),
	@Other nvarchar(max)
AS
BEGIN
	BEGIN TRAN
	BEGIN TRY
		SET NOCOUNT ON;
		
		DECLARE @companyId int
		DECLARE @statusId int
		SELECT @companyId = CompanyID	
			FROM [Request] 
			INNER JOIN [RequestType] ON [RequestType].RequestTypeID = [Request].RequestTypeID
			WHERE [Request].RequestID = @RequestID
		SELECT @statusId = MasterList.MasterListID
			FROM MasterList
			WHERE CompanyID = @companyId AND [Name] = 'Status' AND [Value] = 'REJECT'
			
		UPDATE [Request] SET 
			RejectedBy = @CreatedBy, 
			StatusID = @statusId,
			RejectedOn = GETDATE()
			WHERE [RequestID] = @RequestID

		INSERT INTO [RequestReject] (RequestID, Reason, ReasonOther, CreatedBy, CreatedOn)
			VALUES (@RequestID, @Reason, @Other, @CreatedBy, GETDATE())
		
		SELECT @@IDENTITY

		COMMIT TRAN
	END TRY
    BEGIN CATCH
		ROLLBACK TRAN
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

		RAISERROR ('NotUsed_SaveCaseReject: %d: %s', 16, 1, @error, @message);

	END CATCH

END

GO

