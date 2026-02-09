
        
CREATE PROCEDURE [dbo].[Usp_SC_JobSeeker_GetAllJobs]         
             
/*                        
 Author   : Haresh                         
 Created date : 04 Nov 2025                        
 Description  : List Of open requirement to display in TalentArbor job seeker search requirement                        
 EXEC [dbo].[Usp_SC_JobSeeker_GetAllJobs]        
     @PageNo              = 1,        
     @PageSize            = 50,        
     @Keywords            = null,        
     @CityIDs             = NULL,        
     @StateIDs            = NULL,        
     @CountryID           = 1,        
     @ZipCodeIds          = NULL,        
     @ZipCode             = NULL,        
     @Miles               = 20,        
     @CategoryID          = null,        
     @RemoteOptionTypeID  = NULL,        
     @JobTypes            = NULL,        
     @CandidateID         = 0,        
     @CompanyID           = 0,        
     @TalentChannelID     = 2,        
     @ClientID            = 0,        
     @RegionName          = null,        
     @MinExp              = 0,        
     @MaxExp              = 0,        
     @Education           = NULL;        
        
*/           
 --declare          
@PageNo INT = 1,        
@PageSize INT = 50,                
@Keywords NVARCHAR(500) = '""',                
@CityIDs VARCHAR(2000) = NULL,                
@StateIDs VARCHAR(2000) = NULL,                
@CountryID INT = NULL,                
@ZipCodeIds AS NVARCHAR(2000) = NULL,                
@ZipCode CHAR(11) = NULL,                
@Miles INT = 0,                
@CategoryID VARCHAR(200) = 0,                
@RemoteOptionTypeID VARCHAR(200) = NULL,                
@JobTypes VARCHAR(25) = NULL,                
@CandidateID INT = 0,                
@CompanyID INT = 0,                
@TalentChannelID INT = 3,                
@ClientID INT = 0,          
@RegionName             VARCHAR(50)     = NULL,          
@ExperienceIDs VARCHAR(50) =NULL,      
@Education              VARCHAR(50)     = NULL          
        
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
    
  IF(@TalentChannelID=0)        
 BEGIN        
  SET @TalentChannelID=3      
  SET @CompanyID=0        
 END      
 else IF(@TalentChannelID=2)        
 BEGIN        
  SET @TalentChannelID=2      
  SET @CompanyID=14        
 END      
  IF OBJECT_ID('tempdb..#BasicTemp') IS NOT NULL        
    DROP TABLE #BasicTemp;        
        
   CREATE TABLE #BasicTemp        
 (        
  RequirementID                INT ,        
  RequirementCode              NVARCHAR(50),        
  RemoteOptionTypeID           INT NULL,        
  RemoteOptionTypeName         NVARCHAR(100) NULL,        
  JobTitleText                 NVARCHAR(200),        
  CreatedDate                  DATETIME,        
  RequirementOpenDate          DATETIME NULL,        
  RequirementDuration          NVARCHAR(50) NULL,        
  RequirementCloseTentativeDate DATETIME NULL,        
  RequirementJobDescriptionText NVARCHAR(MAX) NULL,     
  SelectionID                  INT NULL,        
  RequirementAddress           NVARCHAR(500) NULL,        
  StatusName                   NVARCHAR(100) NULL,        
  CategoryName                 NVARCHAR(100) NULL,        
  JobPostDuration              NVARCHAR(50) NULL,        
  ShareUrl                     NVARCHAR(500) NULL,        
  ClientID                     INT NULL,        
  TalentChannelID              INT NULL,        
  CandidateRequirementActivityTxnID INT NULL,        
  ViewDate                     DATETIME NULL,        
  JobTypeText     NVARCHAR(100) NULL,        
  DepartmentName               NVARCHAR(100) NULL,        
  CountryShortName             NVARCHAR(10) NULL,        
  StateShortName               NVARCHAR(10) NULL,        
  StateName                    NVARCHAR(100) NULL,        
  CityName                     NVARCHAR(100) NULL,        
  TotalCount                   INT NULL        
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
     --,@CompanyID=CompanyID          
  FROM LinkedServerMaster WITH (NOLOCK)                  
  WHERE LinkedServerID = @LinkedServerID                  
  AND ((@TalentChannelID IS NULL                  
  OR @TalentChannelID = 0)                  
  OR @TalentChannelID = TalentChannelID)                  
  DECLARE @query NVARCHAR(MAX);                
             
  DECLARE @Result INT = 0                
  DECLARE @StoredProcedureName VARCHAR(150) = 'Usp_SC_LinkedServer_GetAllJobs'                
                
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
         
     SET @query = '                      
          EXEC [' + @LinkedServerName + '].' + @DatabaseName + '.dbo.Usp_SC_LinkedServer_GetAllJobs               
			@PageNo = ' + CAST(@PageNo AS NVARCHAR(20)) + ',                                   
            @PageSize = ' + CAST(@PageSize AS NVARCHAR(20)) + ',                          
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
		    @RegionName = '+ ISNULL('N''' + @RegionName + '''', 'NULL') + ',         
		    @ExperienceIDs = '+ ISNULL('N''' + @ExperienceIDs + '''', 'NULL') + ',    
		    @Education = '+ ISNULL('N''' + @Education + '''', 'NULL')        
        
   PRINT @query                
   INSERT INTO #BasicTemp(        
   RequirementID,        
   RequirementCode,        
   RemoteOptionTypeID,        
   RemoteOptionTypeName,        
   JobTitleText,        
   CreatedDate,        
   RequirementOpenDate,        
   RequirementDuration,        
   RequirementCloseTentativeDate,        
   RequirementJobDescriptionText,        
   SelectionID,        
   RequirementAddress,        
   StatusName,        
   CategoryName,        
   JobPostDuration,        
   ShareUrl,        
   ClientID,        
   TalentChannelID,        
   CandidateRequirementActivityTxnID,        
   ViewDate,        
   JobTypeText,        
   DepartmentName,        
   CountryShortName,        
   StateShortName,        
   StateName,        
   CityName,        
   TotalCount        
  )        
     EXEC sp_executesql @query;                
    END                
   END                
   ELSE                
   BEGIN                
    IF (@Result = 1)                
    BEGIN                
                
     SET @query = '                      
          EXEC [' + @LinkedServerName + '].' + @DatabaseName + '.dbo.Usp_SC_LinkedServer_GetAllJobs               
   @PageNo = ' + CAST(@PageNo AS NVARCHAR(20)) + ',                                   
            @PageSize = ' + CAST(@PageSize AS NVARCHAR(20)) + ',                          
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
   @RegionName = '+ ISNULL('N''' + @RegionName + '''', 'NULL') + ',         
   @ExperienceIDs = '+ ISNULL('N''' + @ExperienceIDs + '''', 'NULL') + ',        
   @Education = '+ ISNULL('N''' + @Education + '''', 'NULL')              
           
   PRINT @query             
   INSERT INTO #BasicTemp(        
   RequirementID,        
   RequirementCode,        
   RemoteOptionTypeID,        
   RemoteOptionTypeName,        
   JobTitleText,        
   CreatedDate,        
   RequirementOpenDate,        
   RequirementDuration,        
   RequirementCloseTentativeDate,        
   RequirementJobDescriptionText,        
   SelectionID,        
   RequirementAddress,        
   StatusName,        
   CategoryName,        
   JobPostDuration,        
   ShareUrl,        
   ClientID,        
   TalentChannelID,        
   CandidateRequirementActivityTxnID,        
   ViewDate,        
   JobTypeText,        
   DepartmentName,        
   CountryShortName,        
   StateShortName,        
   StateName,        
   CityName,        
   TotalCount       
  )        
     EXEC sp_executesql @query;                 
    END                
   END                
  END                
                
  SET @Min = @Min + 1                
  END                
  SELECT * FROM #BasicTemp                
  ORDER BY CreatedDate DESC                
  --OFFSET @FirstRec ROWS FETCH NEXT @PageSize ROWS ONLY                
                
  DROP TABLE #BasicTemp                
  DROP Table #tmpChannel          
 END TRY                
 BEGIN CATCH                
  EXEC dbo.uspErrorHandling;                
 END CATCH;                
END;

GO

