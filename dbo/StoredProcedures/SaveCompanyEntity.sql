CREATE PROCEDURE [SaveCompanyEntity]
	@CompanyId int,
	@EntityId nvarchar(max),
	@CreatedBy int
AS
BEGIN
	BEGIN TRAN
	BEGIN TRY
		SET NOCOUNT ON;
		DECLARE @tblEntity TABLE(ID INT)
		INSERT INTO @tblEntity SELECT ID FROM [fnStringToIntArray](@EntityId)

		--Deactive all first.
		UPDATE [CompanyEntity] SET [IsActive] = 0 WHERE [CompanyID] = @CompanyId 
		UPDATE [CompanyEntity] SET [IsActive] = 1 WHERE [CompanyID] = @CompanyId AND EntityID IN (SELECT ID FROM @tblEntity)
		INSERT INTO [CompanyEntity] ([CompanyID],[EntityID],[IsActive],[CreatedBy],[CreatedOn])
			SELECT @CompanyId, tblEntity.ID, 1, @CreatedBy, GETDATE() 
			From @tblEntity as tblEntity 
			WHERE ID NOT IN (SELECT EntityID FROM CompanyEntity WHERE [CompanyID] = @CompanyId)

		--SELECT @@IDENTITY 

		COMMIT TRAN
	END TRY
    BEGIN CATCH
		DECLARE @error INT, @message VARCHAR(4000);
		SELECT @error = ERROR_NUMBER(), @message = ERROR_MESSAGE();
		ROLLBACK TRAN

		INSERT INTO [ErrorLog]
			   ([FileName],[DateTime],[ErrorMessage],[UserID],[ErrorType],[TargetSite],[LineNumber],[MethodName],[ProjectType])
		 VALUES
			   (ERROR_PROCEDURE(),GETDATE(),@message,null,@error,null,ERROR_LINE(),null,'SQL')
		
		RAISERROR ('SaveCompanyEntity: %d: %s', 16, 1, @error, @message);
	END CATCH
END

GO

