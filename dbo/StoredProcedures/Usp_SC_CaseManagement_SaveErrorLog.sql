

CREATE PROCEDURE [Usp_SC_CaseManagement_SaveErrorLog]
	@UserId INT = 0,
	@ErrorMessage nvarchar(max),
	@ErrorType nvarchar(max),
	@TargetSite nvarchar(max),
	@LineNumber int,
	@FileName nvarchar(50),
	@MethodName nvarchar(100),
	@ProjectType nvarchar(100)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

		INSERT INTO [CaseManagementErrorLog]
			   ([FileName]
			   ,[DateTime]
			   ,[ErrorMessage]
			   ,UserID
			   ,ErrorType
			   ,TargetSite
			   ,LineNumber
			   ,MethodName
			   ,[ProjectType]
			   )
		 VALUES
			   (@FileName
			   ,GETDATE()
			   ,@ErrorMessage
			   ,@UserId
			   ,@ErrorType
			   ,@TargetSite
			   ,@LineNumber
			   ,@MethodName
			   ,@ProjectType
			   )
		SELECT @@IDENTITY
	
END

GO

