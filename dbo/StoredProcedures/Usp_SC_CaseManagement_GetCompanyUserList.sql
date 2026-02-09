CREATE PROCEDURE [Usp_SC_CaseManagement_GetCompanyUserList]        
-- ================================================================================================          
-- Author  : Haresh Kyada          
-- Created on :           
-- Description : Get Company User List          
-- Parameters : 
/*
	EXEC [Usp_SC_CaseManagement_GetCompanyUserList] 
	@CompanyID=0, 
	@ClientID=4, 
	@UserID=1081, 
	@SearchText='haresh'
*/
        
-- Update History :-        
	-- Updated By: Hrishikesh Nangare        
	-- Updated On: 15/05/2024         
	-- Description: added #keyvalue temp table.      
   
-- Updated By: Hrishikesh Nangare        
	-- Updated On: 23/05/2024         
	-- Description: Change input parameter. Declare @ClientIDs & @UserIDs for selecting client specific users.  

-- Update History :-        
	-- Updated By: Hrishikesh Nangare        
	-- Updated On: 3/12/2024         
	-- Description: added parameter @CompanyID - For company wise ticketing system. 
	
	-- Updated By: Hrishikesh Nangare        
	-- Updated On: 18/02/2025         
	-- Description: added UserCompanyTxn table in the join. 

	-- Updated By: Hrishikesh Nangare        
	-- Updated On: 04/04/2025         
	-- Description: Added parameter @SearchText and update where condition.
-- =================================================================================================        

@CompanyID TINYINT = 0,        
@ClientID INT = 0,          
@UserID INT = 0,
@SearchText VARCHAR(100) = NULL  
AS          
BEGIN          
		BEGIN TRY          
		SET NOCOUNT ON;    
 
			DECLARE @ParentClientID INT

			SELECT @ParentClientID=ParentClientID FROM CaseManagementClient WITH(NOLOCK) 
			WHERE ClientID=@ClientID
			
			SELECT  
				um.UserID, 
				um.DisplayuserName AS DisplayUserName, 
				um.UserEmail
			FROM UserMaster um WITH(NOLOCK)
			--INNER JOIN UserCompanyTxn uct WITH(NOLOCK)
			--	ON uct.UserID = um.UserID
			INNER JOIN ClientUserTxn cut WITH(NOLOCK)
				ON um.UserID=cut.UserID
			WHERE ISNULL(cut.ClientID, @ParentClientID) = @ParentClientID
				AND (
						(@SearchText IS NOT NULL AND @SearchText <> '' AND 
						(
							um.DisplayUserName LIKE '%' + @SearchText + '%' 
							OR um.UserEmail LIKE '%' + @SearchText + '%'
						)
					)
					OR ((@SearchText IS NULL OR @SearchText = '') AND 1 = 1)
				)
			AND UM.IsActive = 1 
			ORDER BY um.DisplayUserName ASC 
			
			
			--SELECT 
			--	CONVERT(varchar(20),Um.UserID) AS value, 
			--	DisplayuserName + '('+UserEmail +')'AS text 
			--FROM UserMaster um WITH(NOLOCK)
			--INNER JOIN UserCompanyTxn uct WITH(NOLOCK)
			--ON uct.UserID = um.UserID
			--INNER JOIN ClientUserTxn cut WITH(NOLOCK)
			--ON um.UserID=cut.UserID
			--WHERE cut.ClientID=@ParentClientID 
			--AND UM.IsActive=1
			--AND uct.CompanyID=@CompanyID;

			--DECLARE @DatabaseName NVARCHAR(50)          
			--DECLARE @TableName NVARCHAR(50)           
			--DECLARE @ValueField NVARCHAR(50)           
			--DECLARE @TextField NVARCHAR(100)         
			--DECLARE @CategoryID INT          
			--DECLARE @ClientIDs VARCHAR(MAX) = ''      
			--DECLARE @UserIDs VARCHAR(MAX) = ''      
      
			--SELECT  @UserIDs  = COALESCE(@UserIDs + ',', '') + CONVERT(VARCHAR, UserID)    
			--FROM UserMaster   WITH(NOLOCK) WHERE USERID IN(SELECT USERID     
			--FROM ClientUserTxn  WITH(NOLOCK) where ClientID IN (Select clientID from ClientUserTxn   WITH(NOLOCK) where  Userid = @UserID ))    
      	 
			--SELECT   @DatabaseName = DatabaseName,      @TableName = TableName,      
			--@ValueField = ValueField,      @TextField = TextField          
			--FROM [CaseManagementClient] WITH(NOLOCK)          
			--Where [CaseManagementClient].ClientID = @ClientID          
          
			--DECLARE @Query nvarchar(max)          
          
			--CREATE TABLE #keyvalue        
			--(        
			--Value1 NVARCHAR(MAX),        
			--Text1  NVARCHAR(MAX)         
			--)        
    
			--SET @Query = 'INSERT INTO #keyvalue SELECT ' + CAST(@ValueField AS NVARCHAR(10))+ ' AS value, ' + @TextField + ' AS text ' +           
			--'FROM [' + @DatabaseName + '].[DBO].[' + @TableName + '] '          
        
			----SET @Query = 'SELECT ' + @TextField + ' AS text, ' + @ValueField + ' AS value ' +         
			----'FROM [' + @DatabaseName + '].[DBO].[' + @TableName + '] '          
        
			--IF (@UserIDs IS NOT NULL AND @UserIDs <> '')          
			--BEGIN         
			-- SET @Query = @Query + 'INNER JOIN dbo.fnStringToIntArray(@UserIDs) As Users ON ' + @ValueField + '= Users.ID '          
			-- --SET @Query = @Query + 'INNER JOIN dbo.fnStringToIntArray(@Users) AS Users ON CONVERT(VARCHAR(MAX), ' + @ValueField + ') = CONVERT(VARCHAR(MAX), Users.ID) ';        
			--END          
    
			----SET @Query = @Query + 'WHERE ClientID = @ClientID ' +          
			--SET @Query = @Query + 'ORDER BY ' + @TextField           
          
			--EXEC SP_EXECUTESQL @QUERY,           
			--N'@ClientID INT , @UserIDs varchar(max)',          
			--@ClientID, @UserIDs          
        
			--SELECT Value1[value],Text1[text] FROM #keyvalue        
		END TRY          
		BEGIN CATCH          
			EXEC uspErrorHandling          
		END CATCH          
END

GO

