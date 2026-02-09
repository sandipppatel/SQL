
  
CREATE PROCEDURE [dbo].[Usp_SC_LinkedServer_All_Requirement_V1]        
/*                
-- Author:        sunil Jadhav      
-- Create date:   30-10-2025        
 Description    : List Of open requirement to display in TalentArbor job seeker search requirement 
 Based SP Name  : Usp_SC_LinkedServer_All_Requirement
 Version        : V1
 Parameters     : EXEC  [dbo].[Usp_SC_LinkedServer_All_Requirement_v1]                
     @Keywords = null,                
     @CityIDs = null,                
     @StateIDs = null,                
     @CountryID = 1,                
     @ZipCodeIds = null,                
     @ZipCode = NULL,                
     @Miles = 0,                
     @CategoryID = NULL,                
     @RemoteOptionTypeID=null,                
     @JobTypes = NULL,                
     @CandidateID =0,                    
     @CompanyID =0,  
     @TalentChannelID  = 2,        
     @ClientID  = 0  
                   
          
---------------------Update History --------------------------          
Sr no    Name    Date    Description           
1. Sandip Patel.  05 Sep 2025  Rewrite The Stored Proc for optimized purpose.


Declare  
 */   
@PageNo                 INT             = 1,        
@PageSize               INT             = 50,        
@Keywords               NVARCHAR(500)   = '""',        
@CityIDs                VARCHAR(2000)   = NULL,        
@StateIDs               VARCHAR(2000)   = NULL,        
@CountryID              INT             = NULL,        
@ZipCodeIds AS          NVARCHAR(2000)  = NULL,        
@ZipCode                CHAR(11)        = NULL,        
@Miles                  INT             = 0,        
@CategoryID             VARCHAR(200)    = 0,        
@RemoteOptionTypeID     VARCHAR(200)    = NULL,        
@JobTypes               VARCHAR(25)     = NULL,        
@CandidateID            INT             = 0,        
@CompanyID              INT             = 0,        
@TalentChannelID        INT             = 2,        
@ClientID               INT             = 0,  
@RegionName             VARCHAR(50)     = NULL  
AS        
BEGIN        
 BEGIN TRY        
  SET NOCOUNT ON;        
        
  DECLARE @FirstRec INT        
        
        
  IF @PageNo = 0        
  BEGIN        
   SET @PageNo = 1;        
  END;        
        
  SELECT        
   @FirstRec = (@PageNo - 1) * @PageSize;        
        
  DECLARE @Min INT = 0          
  DECLARE @Max INT = 0          
          
  SELECT          
   ROW_NUMBER() OVER (ORDER BY LinkedServerID) RowNum          
     ,LinkedServerID INTO #tmpChannel          
  FROM LinkedServerMaster WITH (NOLOCK);          
         
  DECLARE @CountryName VARCHAR(150) = NULL        
  SELECT        
   @CountryName = CM.CountryName        
  FROM CountryMaster CM WITH (NOLOCK)        
  WHERE CM.CountryID = @CountryID        
  IF (@CountryID = 0)        
  BEGIN        
   SET @CountryName = NULL        
  END        
      
  CREATE TABLE #BasicTemp (        
   RequirementID INT        
     ,RequirementCode VARCHAR(150)        
     ,RemoteOptionTypeID INT        
     ,RemoteOptionTypeName VARCHAR(100)        
     ,JobTitleText VARCHAR(200)        
     ,CreatedDate DATETIME        
     ,RequirementOpenDate DATETIME        
     ,RequirementDuration VARCHAR(150)        
     ,RequirementCloseTentativeDate DATETIME        
     ,RequirementJobDescriptionText VARCHAR(350)        
     ,SelectionID INT        
     ,RequirementAddress VARCHAR(500)        
     ,StatusName VARCHAR(150)        
     ,CategoryName VARCHAR(150)        
     ,JobPostDuration VARCHAR(100)        
     ,ShareUrl VARCHAR(150)        
     ,ClientID INT        
     ,TalentChannelID INT        
     ,CandidateRequirementActivityTxnID INT        
     ,ViewDate DATETIME        
     ,JobTypeText VARCHAR(150)        
     ,DepartmentName VARCHAR(250)        
     ,CountryShortName VARCHAR(3)        
     ,StateShortName VARCHAR(3)        
     ,CityName NVARCHAR(300)        
  );        
        
   SELECT          
   @Min = MIN(RowNum)          
     ,@Max = MAX(RowNum)          
  FROM #tmpChannel      
    
  WHILE (@Min <= @Max)        
  BEGIN        
        
 DECLARE @LinkedServerID INT = 0          
  SELECT          
   @LinkedServerID = LinkedServerID          
  FROM #tmpChannel          
  WHERE rownum = @Min;       
  DECLARE @LinkedServerName VARCHAR(100)          
      ,@DatabaseName VARCHAR(100)          
      ,@IsLinkedServer BIT = 0          
      ,@IsActive BIT = 0          
      ,@IsLinked BIT = 0  
    
  SELECT          
   @LinkedServerName = LinkedServerName          
     ,@DatabaseName = DatabaseName          
     ,@IsLinkedServer = IsLinkedServer          
     ,@IsActive = IsActive  
  ,@CompanyID=CompanyID  
  FROM LinkedServerMaster WITH (NOLOCK)          
  WHERE LinkedServerID = @LinkedServerID          
  AND ((@TalentChannelID IS NULL          
  OR @TalentChannelID = 0)          
  OR @TalentChannelID = TalentChannelID)          
  DECLARE @query NVARCHAR(MAX);        
     
  DECLARE @Result INT = 0        
  DECLARE @StoredProcedureName VARCHAR(150) = 'Usp_SC_LinkedServer_GetAll_Requirement_V1'        
        
  IF (@IsActive = 1)        
  BEGIN        
   DECLARE @SqlQuery NVARCHAR(MAX) = 'IF EXISTS (              
        SELECT 1              
    FROM [' + @LinkedServerName + '].[' + @DatabaseName + '].sys.procedures              
        WHERE name = ''' + @StoredProcedureName + '''              
       )              
       SET @Result = 1              
       ELSE              
       SET @Result = 0'        
   -- Execute the dynamic query using sp_executesql              
   EXEC sp_executesql @SqlQuery        
         ,N'@Result INT OUTPUT'        
         ,@Result OUTPUT        
        
   IF (@IsLinkedServer = 1        
    AND @Result = 1)        
   BEGIN        
    IF EXISTS (SELECT        
       1        
      FROM sys.servers        
      WHERE name = @LinkedServerName        
      AND is_linked = 1)        
    BEGIN        
     SET @IsLinked = 1        
    END        
        
    IF (@IsLinked = 1)        
    BEGIN        
     --SET @query='EXEC ['+@LinkedServerName+'].'+@DatabaseName+'.dbo.Usp_SC_LinkedServer_GetAll_Requirement'              
     --SET @query = 'EXEC ['+@LinkedServerName+'].'+@DatabaseName+'.dbo.Usp_SC_LinkedServer_GetAll_Requirement'              
     -- @Param1 = N''' + @Parameter1 + ''',              
     -- @Param2 = ' + CAST(@Parameter2 AS NVARCHAR(20));              
     SET @query = '              
          EXEC [' + @LinkedServerName + '].' + @DatabaseName + '.dbo.Usp_SC_LinkedServer_GetAll_Requirement_V1               
            @Keywords = ' + ISNULL('N''' + @Keywords + '''', 'NULL') + ',              
            @CityIDs = ' + ISNULL('N''' + @CityIDs + '''', 'NULL') + ',              
            @StateIDs =' + ISNULL('N''' + @StateIDs + '''', 'NULL') + ',              
            @CountryName =' + ISNULL('N''' + @CountryName + '''', 'NULL') + ',              
            @ZipCodeIds = ' + ISNULL('N''' + @ZipCodeIds + '''', 'NULL') + ',              
            @ZipCode = ' + ISNULL('N''' + @ZipCode + '''', 'NULL') + ',              
            @Miles = ' + CAST(@Miles AS NVARCHAR(20)) + ',              
            @CategoryID = ' + ISNULL('N''' + @CategoryID + '''', 'NULL') + ',              
            @RemoteOptionTypeID = ' + ISNULL('N''' + @RemoteOptionTypeID + '''', 'NULL') + ',              
            @JobTypes =' + ISNULL('N''' + @JobTypes + '''', 'NULL') + ',              
            @CandidateID = ' + CAST(@CandidateID AS NVARCHAR(20)) + ',              
            @CompanyID = ' + CAST(@CompanyID AS NVARCHAR(20)) + ',              
            @ClientID = ' + CAST(@ClientID AS NVARCHAR(20)) + ',  
   @RegionName = '+ ISNULL('N''' + @RegionName + '''', 'NULL')        
        
     PRINT @query        
     INSERT INTO #BasicTemp (RequirementID        
     , RequirementCode        
     , RemoteOptionTypeID        
     , RemoteOptionTypeName        
     , JobTitleText        
     , CreatedDate        
     , RequirementOpenDate        
     , RequirementDuration        
     , RequirementCloseTentativeDate        
     , RequirementJobDescriptionText        
     , SelectionID        
     , RequirementAddress        
     , StatusName        
     , CategoryName        
     , JobPostDuration        
    , ShareUrl        
     , ClientID        
     , TalentChannelID        
     , CandidateRequirementActivityTxnID        
     , ViewDate        
     , JobTypeText        
     , DepartmentName        
     , CountryShortName        
     , StateShortName        
     , CityName)        
     EXEC sp_executesql @query;        
    END        
   END        
   ELSE        
   BEGIN        
    IF (@Result = 1)        
    BEGIN        
     --SET @query='EXEC ['+@LinkedServerName+'].'+@DatabaseName+'.dbo.Usp_SC_LinkedServer_GetAll_Requirement'              
     --SET @query = 'EXEC ['+@LinkedServerName+'].'+@DatabaseName+'.dbo.Usp_SC_LinkedServer_GetAll_Requirement'              
     -- @Param1 = N''' + @Parameter1 + ''',              
     -- @Param2 = ' + CAST(@Parameter2 AS NVARCHAR(20));              
     SET @query = '              
          EXEC [' + @LinkedServerName + '].' + @DatabaseName + '.dbo.Usp_SC_LinkedServer_GetAll_Requirement_V1               
            @Keywords = ' + ISNULL('N''' + @Keywords + '''', 'NULL') + ',              
            @CityIDs = ' + ISNULL('N''' + @CityIDs + '''', 'NULL') + ',              
            @StateIDs =' + ISNULL('N''' + @StateIDs + '''', 'NULL') + ',              
            @CountryName =' + ISNULL('N''' + @CountryName + '''', 'NULL') + ',              
            @ZipCodeIds = ' + ISNULL('N''' + @ZipCodeIds + '''', 'NULL') + ',              
            @ZipCode = ' + ISNULL('N''' + @ZipCode + '''', 'NULL') + ',              
            @Miles = ' + CAST(@Miles AS NVARCHAR(20)) + ',              
            @CategoryID = ' + ISNULL('N''' + @CategoryID + '''', 'NULL') + ',              
            @RemoteOptionTypeID = ' + ISNULL('N''' + @RemoteOptionTypeID + '''', 'NULL') + ',              
            @JobTypes =' + ISNULL('N''' + @JobTypes + '''', 'NULL') + ',              
            @CandidateID = ' + CAST(@CandidateID AS NVARCHAR(20)) + ',              
   @CompanyID = ' + CAST(@CompanyID AS NVARCHAR(20)) + ',              
            @ClientID = ' + CAST(@ClientID AS NVARCHAR(20))  + ',  
   @RegionName = '+ ISNULL('N''' + @RegionName + '''', 'NULL')        
     PRINT @query        
     INSERT INTO #BasicTemp (RequirementID        
     , RequirementCode        
     , RemoteOptionTypeID        
     , RemoteOptionTypeName        
     , JobTitleText        
     , CreatedDate        
     , RequirementOpenDate        
     , RequirementDuration        
     , RequirementCloseTentativeDate        
     , RequirementJobDescriptionText        
     , SelectionID        
     , RequirementAddress        
     , StatusName        
     , CategoryName        
     , JobPostDuration        
     , ShareUrl        
     , ClientID        
     , TalentChannelID        
     , CandidateRequirementActivityTxnID        
     , ViewDate        
     , JobTypeText        
     , DepartmentName        
     , CountryShortName        
     , StateShortName        
     , CityName)        
     EXEC sp_executesql @query;        
    END        
   END        
  END        
        
  SET @Min = @Min + 1        
  END        
  SELECT        
   *        
     ,TotalCount = COUNT(0) OVER ()        
  FROM #BasicTemp        
  ORDER BY CreatedDate DESC        
  OFFSET @FirstRec ROWS FETCH NEXT @PageSize ROWS ONLY        
        
  DROP TABLE #BasicTemp        
  DROP Table #tmpChannel  
 END TRY        
 BEGIN CATCH        
  EXEC dbo.uspErrorHandling;        
 END CATCH;        
END;

GO

