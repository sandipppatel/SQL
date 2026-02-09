CREATE PROCEDURE [GetRequestTypeControlScreenMappingList] (@CompanyID INT)
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		SELECT 
				[CM_RequestTypeControlScreen].*,
				[CM_RequestType].[Name] AS RequestTypeName,
				[CM_RequestTypeControl].[Label] AS RequestTypeControlName,
				[CM_MasterList].Value AS EntityName
			FROM [CM_RequestTypeControlScreen] WITH(NOLOCK)
			INNER JOIN [CM_RequestType] WITH(NOLOCK) ON CM_RequestType.RequestTypeID = [CM_RequestTypeControlScreen].RequestTypeID
			INNER JOIN [CM_RequestTypeControl] WITH(NOLOCK) ON [CM_RequestTypeControl].RequestTypeControlID = [CM_RequestTypeControlScreen].RequestTypeControlID
			INNER JOIN CM_MasterList WITH(NOLOCK) ON CM_MasterList.MasterListID = CM_RequestType.EntityID
			WHERE [CM_RequestType].CompanyID = @CompanyID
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

		RAISERROR ('SC_CM_GetRequestTypeControlScreenMappingList: %d: %s', 16, 1, @error, @message);

	END CATCH
END

GO

