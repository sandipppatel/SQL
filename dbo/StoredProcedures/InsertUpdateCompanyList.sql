-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [InsertUpdateCompanyList]

	@ID INT = 0,
	--@Name varchar(50),
	@Value varchar(100),
	@SortOrder int,
	@CreatedBy int,
	--@CreatedOn datetime,
	@UpdatedBy int
	--@UpdatedOn datetime
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	IF(@ID = 0)
	Begin

		INSERT INTO [dbo].[MasterList]
			   ([Name]
			   ,[Value]
			   ,[SortOrder]
			   ,[CreatedBy]
			   ,[CreatedOn])
		 VALUES
			   ('Company'
			   ,@Value
			   ,@SortOrder
			   ,@CreatedBy
			   ,GETDATE())
	End
	Else
	Begin
		UPDATE [dbo].[MasterList]
		   SET [Value] = @Value
			  ,[SortOrder] = @SortOrder
			  ,[UpdatedBy] = @UpdatedBy
			  ,[UpdatedOn] = GETDATE()
		 WHERE MasterListID = @ID
	End



END

GO

