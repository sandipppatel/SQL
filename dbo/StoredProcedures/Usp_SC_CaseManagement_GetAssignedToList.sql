
  
  
CREATE PROCEDURE [dbo].[Usp_SC_CaseManagement_GetAssignedToList]  
 @ClientID INT = 0,  
 @EntityID INT,  
 @Roles varchar(max) = '',  
 @Users varchar(max) = ''  
 --@ClientID INT=0  
 /*  
 exec GetAssignedToList 2,1080,null,null,1307  
 */  
AS  
BEGIN  
 BEGIN TRY  
  SET NOCOUNT ON;  
  DECLARE @DatabaseName nvarchar(50)  
  DECLARE @TableName nvarchar(50)   
  DECLARE @ValueField nvarchar(50)   
  DECLARE @TextField nvarchar(100)   
  DECLARE @Query nvarchar(max)  
  --SET @ClientID=0  
  IF(@ClientID=0 OR @ClientID<>2)  
   BEGIN  
    SELECT   
      @DatabaseName = AssignedTo_DatabaseName,  
      @TableName = AssignedTo_TableName,  
      @ValueField = AssignedTo_ValueField,  
      @TextField = AssignedTo_TextField  
     FROM [CaseManagementEntityDatabaseSetup]  
     Where [CaseManagementEntityDatabaseSetup].EntityID = @EntityID  
  
       
  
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
  
    EXEC SP_EXECUTESQL @QUERY,   
     N'@ClientID INT , @EntityID INT, @Roles varchar(max), @Users varchar(max)',   
     @ClientID, @EntityID, @Roles, @Users  
   END  
  ELSE  
   BEGIN  
    SELECT   
      @DatabaseName = AssignedTo_DatabaseName,  
      @TableName = AssignedTo_TableName,  
      @ValueField = AssignedTo_ValueField,  
      @TextField = AssignedTo_TextField  
     FROM [CaseManagementEntityDatabaseSetup]  
     Where [CaseManagementEntityDatabaseSetup].EntityID = @EntityID  
  
  
     SET @Query = ';with tmp as (SELECT UM.' + @ValueField + ' AS Value, ' + @TextField + ' AS Text ' +   
        ' FROM [' + @DatabaseName + '].[DBO].[' + @TableName + '] UM' +  
        ' INNER JOIN [' + @DatabaseName + '].[DBO].[ClientuserTxn] CM' +  
        ' ON CM.UserID=UM.UserID'  
          
     IF (@Roles IS NOT NULL AND @Roles <> '')  
     BEGIN  
      SET @Query = @Query + ' INNER JOIN dbo.fnStringToIntArray(@Roles) As [CaseManagementRole] ON RoleID = [CaseManagementRole].ID '  
     END  
  
     IF (@Users IS NOT NULL AND @Users <> '')  
     BEGIN  
      SET @Query = @Query + ' INNER JOIN dbo.fnStringToIntArray(@Users) As Users ON id= Users.ID '  
     END  
  
    --SET @Query = @Query + 'WHERE ClientID = @ClientID ' +  
    SET @Query = @Query + ' WHERE CM.ClientID=@ClientID AND UM.IsActive=1'    
    
  
    SET @Query =@Query+ ' UNION All SELECT UM.' + @ValueField + ' AS Value, ' + @TextField + ' AS Text ' +   
        ' FROM [' + @DatabaseName + '].[DBO].[' + @TableName + '] UM' +  
        ' inner join [TalentArbor].[DBO].[rolemaster] rm ' +  
        ' on UM.RoleId=RM.RoleID' +  
         ' where  companyusertypeID=1' +  
         ' AND UM.IsActive=1 )  
        select * from tmp ORDER BY Text'    
         
       print @Query  
       EXEC SP_EXECUTESQL @QUERY,   
        N'@ClientID INT , @EntityID INT, @Roles varchar(max), @Users varchar(max)',   
        @ClientID, @EntityID, @Roles, @Users
     
     
   END  
 END TRY  
    BEGIN CATCH  
  EXEC uspErrorHandling  
 END CATCH  
END

GO

