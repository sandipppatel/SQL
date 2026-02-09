

CREATE PROCEDURE [Usp_SC_CaseManagement_GetRequestNotes]
	@RequestID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		DECLARE @EntityID INT=0
		DECLARE @ClientID INT=0

		SELECT @EntityID=EntityID FROM  [dbo].[CaseManagementRequest] WITH(NOLOCK) WHERE requestID=@requestID
		
		DECLARE @DatabaseName NVARCHAR(50)
		DECLARE @TableName	NVARCHAR(50)	
		DECLARE @ValueField	NVARCHAR(50)	
		DECLARE @TextField	NVARCHAR(100)	
		DECLARE @Roles VARCHAR(50)=NULL
		DECLARE @Users VARCHAR(50)=NULL		
		
		SELECT @DatabaseName = AssignedTo_DatabaseName,
			@TableName = AssignedTo_TableName,
			@ValueField = AssignedTo_ValueField,
			@TextField = AssignedTo_TextField
		FROM [CaseManagementEntityDatabaseSetup] WITH(NOLOCK)
		Where [CaseManagementEntityDatabaseSetup].EntityID = @EntityID

		DECLARE @Query nvarchar(max)
				
		SET @TextField='DisplayUserName'
		SET @Query = 'SELECT ' + @ValueField + ' AS Value, ' + @TextField + ' AS Text ' + 
					'FROM [' + @DatabaseName + '].[DBO].[' + @TableName + '] '

		IF (@Roles IS NOT NULL AND @Roles <> '')
			BEGIN
				SET @Query = @Query + 'INNER JOIN dbo.fnStringToIntArray(@Roles) As [CaseManagementRole] ON RoleID = [CaseManagementRole].ID '
			END

		IF (@Users IS NOT NULL AND @Users <> '')
			BEGIN
				SET @Query = @Query + 'INNER JOIN dbo.fnStringToIntArray(@Users) As Users ON ' + @ValueField + '= Users.ID '
			END

		--SET @Query = @Query + 'WHERE ClientID = @ClientID ' +
		SET @Query = @Query + 'WHERE IsActive=1  ORDER BY ' + @TextField 

		IF OBJECT_ID('tempdb..#UserTemp') IS NOT NULL
			BEGIN
				DROP TABLE #UserTemp;
			END;

		CREATE TABLE #UserTemp(ID INT,TextValue VARCHAR(255))
		
		INSERT INTO #UserTemp (ID,TextValue)
		EXEC SP_EXECUTESQL @QUERY, 
			N'@ClientID INT , @EntityID INT, @Roles varchar(max), @Users varchar(max)', 
			@ClientID, @EntityID,@Roles,@Users

		SELECT 
			[CaseManagementRequestNote].*,
			ut.TextValue as CreatedByName
		FROM [CaseManagementRequestNote] WITH(NOLOCK)
		LEFT JOIN #UserTemp ut ON ut.ID=[CaseManagementRequestNote].CreatedByID
--			TalentArbor.dbo.[UserMaster] ON [CaseManagementRequestNote].CreatedByID = [UserMaster].[UserID]
		WHERE [CaseManagementRequestNote].RequestID = @RequestID
		ORDER BY [CaseManagementRequestNote].CreatedOn DESC

		drop table #UserTemp

	END TRY
    BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH
END

GO

