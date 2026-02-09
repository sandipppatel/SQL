


CREATE PROCEDURE [Usp_SC_CaseManagement_SaveEntityDatabaseSetup]
	@EntityID	int	,
	@DatabaseName nvarchar(50),
	@TableName nvarchar(50),
	@Label nvarchar(50),
	@ValueField nvarchar(50),
	@TextField nvarchar(100),
	@CaseTypeRole_DatabaseName nvarchar(50),	
	@CaseTypeRole_TableName nvarchar(50),
	@CaseTypeRole_ValueField nvarchar(50),	
	@CaseTypeRole_TextField nvarchar(100),
	@AssignedTo_DatabaseName nvarchar(50),	
	@AssignedTo_TableName nvarchar(50),
	@AssignedTo_ValueField nvarchar(50),	
	@AssignedTo_TextField nvarchar(100)
AS
BEGIN
	BEGIN TRAN
	BEGIN TRY
		SET NOCOUNT ON;
		IF NOT EXISTS(SELECT EntityDatabaseSetupID FROM [CaseManagementEntityDatabaseSetup] WHERE EntityID = @EntityID)
		Begin
			INSERT INTO [CaseManagementEntityDatabaseSetup]
				   (EntityID, DatabaseName, TableName, Label, ValueField, TextField,
				    CaseTypeRole_DatabaseName, CaseTypeRole_TableName, CaseTypeRole_ValueField, CaseTypeRole_TextField,
					AssignedTo_DatabaseName, AssignedTo_TableName, AssignedTo_ValueField, AssignedTo_TextField)
			 VALUES
				   (@EntityID, @DatabaseName, @TableName, @Label, @ValueField, @TextField,
				    @CaseTypeRole_DatabaseName, @CaseTypeRole_TableName, @CaseTypeRole_ValueField, @CaseTypeRole_TextField,
					@AssignedTo_DatabaseName, @AssignedTo_TableName, @AssignedTo_ValueField, @AssignedTo_TextField)
			SELECT @@IDENTITY
		End
		Else
		Begin
			UPDATE [CaseManagementEntityDatabaseSetup] SET 
				  DatabaseName = @DatabaseName, 
				  TableName = @TableName, 
				  Label = @Label, 
				  ValueField = @ValueField, 
				  TextField = @TextField,
				  CaseTypeRole_DatabaseName = @CaseTypeRole_DatabaseName, 
				  CaseTypeRole_TableName = @CaseTypeRole_TableName, 
				  CaseTypeRole_ValueField = @CaseTypeRole_ValueField, 
				  CaseTypeRole_TextField = @CaseTypeRole_TextField,
				  AssignedTo_DatabaseName = @AssignedTo_DatabaseName, 
				  AssignedTo_TableName = @AssignedTo_TableName, 
				  AssignedTo_ValueField = @AssignedTo_ValueField, 
				  AssignedTo_TextField = @AssignedTo_TextField
			 WHERE EntityID = @EntityID
			 SELECT EntityDatabaseSetupID FROM CaseManagementEntityDatabaseSetup WHERE EntityID = @EntityID
		End

		COMMIT TRAN

	END TRY
    BEGIN CATCH
		ROLLBACK TRAN

		EXEC uspErrorHandling

	END CATCH

END

GO

