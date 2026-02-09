


CREATE PROCEDURE [Usp_SC_CaseManagement_GetAssignedToListForCase] (@ClientID INT)
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		
		
		DECLARE @DatabaseName	nvarchar(50)
		DECLARE @TableName	nvarchar(50)	
		DECLARE @ValueField	nvarchar(50)	
		DECLARE @TextField	nvarchar(100)	
		DECLARE @Roles varchar(50)=NULL,@Users varchar(50)=NULL		
		DECLARE @EntityID int =2

		IF @ClientID=4
			BEGIN
				SET @EntityID=2
			END
		ELSE
			BEGIN
				SET @EntityID=111
			END

		SELECT 
				@DatabaseName = AssignedTo_DatabaseName,
				@TableName = AssignedTo_TableName,
				@ValueField = AssignedTo_ValueField,
				@TextField = AssignedTo_TextField
			FROM [CaseManagementEntityDatabaseSetup]
			Where [CaseManagementEntityDatabaseSetup].EntityID = @EntityID

		DECLARE @Query nvarchar(max)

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

		CREATE TABLE #UserTemp
		(			
			ID INT,
			TextValue VARCHAR(255),			
		)


			INSERT INTO #UserTemp (ID,TextValue)
		EXEC SP_EXECUTESQL @QUERY, 
			N'@ClientID INT , @EntityID INT, @Roles varchar(max), @Users varchar(max)', 
			@ClientID, @EntityID,@Roles,@Users

			
			select distinct 
			--[CaseManagementRequest].AssignedTo AS Value, 
			--[AssignedToName] As [Text]
			ss.ID AS Value
			,TextValue As [Text] 
		FROM [CaseManagementRequest] WITH(NOLOCK)
		INNER JOIN [CaseManagementRequestType] WITH(NOLOCK)
			ON [CaseManagementRequest].RequestTypeID = [CaseManagementRequestType].RequestTypeID
		cross apply DBO.fnStringToIntArray([CaseManagementRequest].AssignedTo) SD 
		inner join #UserTemp ss on ss.ID=SD.ID
		WHERE [CaseManagementRequestType].ClientID =ClientID
		AND [AssignedToName] IS NOT NULL AND [AssignedToName] <> ''

		
		
		SELECT DISTINCT
		 	[CaseManagementRequest].AssignedTo AS Value, 
			[AssignedToName] As [Text]
		
		FROM [CaseManagementRequest]
		INNER JOIN [CaseManagementRequestType] ON [CaseManagementRequest].RequestTypeID = [CaseManagementRequestType].RequestTypeID
		WHERE [CaseManagementRequestType].ClientID = @ClientID
		AND [AssignedToName] IS NOT NULL AND [AssignedToName] <> ''
		ORDER BY [AssignedToName]


		drop table #UserTemp

	END TRY
    BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH
END

GO

