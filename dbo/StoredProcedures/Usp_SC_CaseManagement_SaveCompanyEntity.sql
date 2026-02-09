

CREATE PROCEDURE [Usp_SC_CaseManagement_SaveCompanyEntity]
	@ClientID int,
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
		UPDATE [CaseManagementClientEntity] SET [IsActive] = 0 WHERE [ClientID] = @ClientID 
		UPDATE [CaseManagementClientEntity] SET [IsActive] = 1 WHERE [ClientID] = @ClientID AND EntityID IN (SELECT ID FROM @tblEntity)
		INSERT INTO [CaseManagementClientEntity] ([ClientID],[EntityID],[IsActive],[CreatedBy],[CreatedOn])
			SELECT @ClientID, tblEntity.ID, 1, @CreatedBy, GETDATE() 
			From @tblEntity as tblEntity 
			WHERE ID NOT IN (SELECT EntityID FROM CaseManagementClientEntity WHERE [ClientID] = @ClientID)

		--SELECT @@IDENTITY 

		COMMIT TRAN
	END TRY
    BEGIN CATCH
		ROLLBACK TRAN
		EXEC uspErrorHandling
	END CATCH
END

GO

