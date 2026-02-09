CREATE PROCEDURE [dbo].[Usp_SC_CaseManagement_GetRequestActivities] 
-- ================================================================================================          
-- Author  : Haresh Kyada          
-- Created on :           
-- Description : Get Request Activities By Request Detail ID       
-- Parameters : EXEC [Usp_SC_CaseManagement_GetRequestActivities] @RequestID= 2785, @ClientID=4    
        
-- Update History :-        
 -- Updated By: Hrishikesh Nangare        
 -- Updated On: 22/05/2024         
 -- Description: Added IF condition for select statement  
 
 -- Updated By: Hrishikesh Nangare        
 -- Updated On: 20/06/2025         
 -- Description: Added CreatedByName in the select statement.
-- =================================================================================================   
@ClientID INT = 0,
@RequestID INT = 0
AS  
BEGIN  
		BEGIN TRY  
		SET NOCOUNT ON;  
			DECLARE @EntityID INT=0      
			SELECT @EntityID=EntityID FROM  [dbo].[CaseManagementRequest] WITH(NOLOCK) 
			WHERE requestID=@requestID  
    
			DECLARE @DatabaseName NVARCHAR(50)  
			DECLARE @TableName NVARCHAR(50)   
			DECLARE @ValueField NVARCHAR(50)   
			DECLARE @TextField NVARCHAR(100)   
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
  
			IF(@ClientID > 0)  
				BEGIN  
					SELECT RA.RequestActivityID,  
						RA.RequestID,  
						RA.CreatedBy,  
						RA.Description,  
						RA.Type,  
						RA.CreatedOn,  
						RA.IP,  
						UM.DisplayUserName AS CreatedByName 
						--ut.TextValue as CreatedByName  
					FROM [CaseManagementRequestActivity] RA WITH (NOLOCK) 
					LEFT JOIN UserMaster UM on RA.CreatedBy = UM.UserID  
					--LEFT JOIN TalentArbor.Dbo.UserMaster UM WITH (NOLOCK) ON RA.CreatedBy = UM.UserID  
					--LEFT JOIN #UserTemp ut ON ut.ID=RA.CreatedBy  
					LEFT OUTER JOIN CaseManagementRequest R WITH (NOLOCK) ON RA.RequestID = R.RequestID  
					LEFT OUTER JOIN CaseManagementRequestType RT WITH (NOLOCK) ON R.RequestTypeID = RT.RequestTypeID  
					WHERE RA.RequestID = @RequestID  
						AND RT.ClientID = @ClientID  
					ORDER BY RA.RequestActivityID DESC;  
				END  
  
		--ELSE  IF(@ClientID = 2)  
		--            BEGIN  
		--                SELECT RA.RequestActivityID,  
		--                       RA.RequestActivityID,  
		--                       RA.CreatedBy,  
		--                       RA.Description,  
		--                       RA.Type,  
		--                       RA.CreatedOn,  
		--                       RA.IP,  
		--                       UM.DisplayUserName AS CreatedByName  
		--             FROM [[CaseManagementRequestActivity]] RA WITH (NOLOCK) --LEFT JOIN UserMaster on RA.CreatedBy = UserMaster.UserMasterID  
		--                     LEFT JOIN RANGAMGS.SourceAbled.dbo.UserMaster UM WITH (NOLOCK) ON RA.CreatedBy = UM.UserID  
		--                     LEFT OUTER JOIN [CaseManagementRequest] R WITH (NOLOCK) ON RA.RequestID = R.RequestID  
		--                     LEFT OUTER JOIN [CaseManagementRequestType] RT WITH (NOLOCK) ON R.RequestTypeID = RT.RequestTypeID  
		--                WHERE RA.RequestID = @RequestID  
		--                      AND RT.ClientID = @ClientID  
		--                ORDER BY RA.RequestActivityID;  
		--            END;   
  
			--BELOW is THE code by kaushik   
			--SELECT   
			--  [[CaseManagementRequestActivity]].*,  
			--  UserMaster.DisplayUserName AS CreatedByName  
			-- FROM [[CaseManagementRequestActivity]]     
			-- LEFT JOIN UserMaster on [[CaseManagementRequestActivity]].CreatedBy = UserMaster.UserMasterID  
			-- WHERE [[CaseManagementRequestActivity]].RequestID = @RequestID  
			-- ORDER BY [[CaseManagementRequestActivity]].RequestActivityID  
  
		END TRY  
		BEGIN CATCH  
			EXEC uspErrorHandling  
		END CATCH;  
END;

GO

