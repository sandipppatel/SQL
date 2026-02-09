


CREATE PROCEDURE [Usp_SC_CaseManagement_AuthenticateUser]    
	@UserID      INT,  
	@CompanyCode VARCHAR(20)  
AS  
BEGIN  
	BEGIN TRY  
		SET NOCOUNT ON;  
	
		DECLARE @DatabaseName nvarchar(50)
		DECLARE @TableName	nvarchar(50)	
		DECLARE @ValueField	nvarchar(50)	
		DECLARE @TextField	nvarchar(100)	

		DECLARE @ClientID INT
		DECLARE @CompanyName nvarchar(100)
		DECLARE @QUERY nvarchar(max)

		SELECT 
			@DatabaseName = DatabaseName,
			@TableName = TableName,
			@ValueField = ValueField,
			@TextField = TextField,
			@ClientID = ClientID,
			@CompanyName = [Name]
		FROM [CaseManagementClient]
		Where [CaseManagementClient].Code = @CompanyCode

		SET @QUERY = 'SELECT UserID AS UserMasterID, 
							UserEmail AS UserEmail, 
							RoleID AS RoleID, 
							DisplayUserName AS DisplayUserName,  
							@ClientID As ClientID,
							@CompanyName AS CompanyName ' + 
						'FROM [' + @DatabaseName + '].[DBO].[' + @TableName + '] ' + 
						'WHERE ' + @ValueField + ' = ' + CAST(@UserID AS VARCHAR)
		
		EXEC SP_EXECUTESQL @QUERY, N'@ClientID INT, @CompanyName nvarchar(100)', @ClientID, @CompanyName
	END TRY  
	BEGIN CATCH  
		EXEC uspErrorHandling
	END CATCH
END

GO

