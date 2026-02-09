CREATE PROCEDURE [GetRequestTypeTitleList]
(@CompanyID INT, @requestTypeID int = null)
AS
BEGIN

	BEGIN TRY

		-- SET NOCOUNT ON added to prevent extra result sets from
		-- interfering with SELECT statements.
		SET NOCOUNT ON;
		SELECT 
				RequestType.Name AS RequestTypeName,
				RequestTypeTitle.*
			FROM RequestType
			INNER JOIN RequestTypeTitle ON RequestType.RequestTypeID = RequestTypeTitle.RequestTypeID
			WHERE RequestType.CompanyID = @CompanyID AND (@requestTypeID IS NULL OR @requestTypeID = 0 OR RequestType.RequestTypeID = @requestTypeID)
			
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

		RAISERROR ('GetRequestTypeTitleList: %d: %s', 16, 1, @error, @message);

	END CATCH
END

GO

