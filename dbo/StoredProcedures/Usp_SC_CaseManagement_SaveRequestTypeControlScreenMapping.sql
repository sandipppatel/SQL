

CREATE PROCEDURE [Usp_SC_CaseManagement_SaveRequestTypeControlScreenMapping]
	@ID INT = 0,
	@RequestTypeID INT,
	@RequestTypeControlID INT,
	@RoleID INT=null,
	@ScreenName varchar(20),
	@RenderType char(1),
	@CreatedBy	int
AS
BEGIN

	BEGIN TRAN
	BEGIN TRY
		-- SET NOCOUNT ON added to prevent extra result sets from
		-- interfering with SELECT statements.
		SET NOCOUNT ON;

		IF(@ID = 0)
		Begin
			INSERT INTO CaseManagementRequestTypeControlScreen
				   (
						RequestTypeID,
						RequestTypeControlID,
						RoleID,
						ScreenName,
						RenderType,
						CreatedBy,
						CreatedOn
				   )
			 VALUES
				   (
						@RequestTypeID,
						@RequestTypeControlID,
						@RoleID,
						@ScreenName,
						@RenderType,
						@CreatedBy,
						GETDATE()
				   )
			SELECT @@IDENTITY
		End
		Else
		Begin
			UPDATE CaseManagementRequestTypeControlScreen SET 
					RequestTypeID=@RequestTypeID,
					RequestTypeControlID=@RequestTypeControlID,
					RoleID=@RoleID,
					ScreenName=@ScreenName,
					RenderType=@RenderType,
					UpdatedBy=@CreatedBy,
					UpdatedOn=GETDATE()
			 WHERE CaseManagementRequestTypeControlScreen.RequestTypeControlScreenID = @ID
			 SELECT @ID
		End

		COMMIT TRAN

	END TRY
    BEGIN CATCH
		ROLLBACK TRAN
		EXEC uspErrorHandling

	END CATCH

END

GO

