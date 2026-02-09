
CREATE PROCEDURE [dbo].[Usp_SC_LinkedServer_GetAll_RequirementOrder_CategoryCount]        
-- =============================================              
-- Author  : Haresh Kyada              
-- Create date : 23 NOV 2023              
-- Description : Get all category with count for Candidate Search jobs              
-- EXEC Usp_SC_LinkedServer_GetAll_RequirementOrder_CategoryCount  @CountryID = 1, @TalentChannelID = 2            
-- EXEC Usp_SC_LinkedServer_GetAll_RequirementOrder_CategoryCount  @CountryID = 1, @TalentChannelID = 3        
-- EXEC Usp_SC_LinkedServer_GetAll_RequirementOrder_CategoryCount   @TalentChannelID = 1001            
-- EXEC Usp_SC_LinkedServer_GetAll_RequirementOrder_CategoryCount  @CountryID = 1, @TalentChannelID = 0            
@Keywords NVARCHAR(500) = '""'        
, @CountryID INT = 0        
, @CityIDs VARCHAR(2000) = NULL        
, @StateIDs VARCHAR(2000) = NULL        
, @ZipCodeIds AS NVARCHAR(2000) = NULL        
, @CandidateID INT = 0        
, @TalentChannelID INT = 0        
, @ClientID INT = 0 
,@RegionName VARCHAR(50) = NULL
AS        
BEGIN        
 BEGIN TRY        
  SET NOCOUNT ON;        
        
  DECLARE @Min INT = 0        
  DECLARE @Max INT = 0        
        
  SELECT        
   ROW_NUMBER() OVER (ORDER BY LinkedServerID) RowNum        
     ,LinkedServerID INTO #tmpChannel        
  FROM LinkedServerMaster WITH (NOLOCK);        
       
	  
  SELECT        
   @Min = MIN(RowNum)        
     ,@Max = MAX(RowNum)        
  FROM #tmpChannel        
  DECLARE @CountryName VARCHAR(150) = 'United States'        
  SELECT        
   @CountryName = CM.CountryName        
  FROM CountryMaster CM WITH (NOLOCK)        
  WHERE CM.CountryID = @CountryID        
  IF (@CountryID = 0)        
  BEGIN        
   SET @CountryName = NULL        
  END        
  CREATE TABLE #BasicTemp (        
   TitleText VARCHAR(150)        
     ,[Count] INT        
     ,Icon VARCHAR(MAX)        
  );        
        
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
	  ,@CompanyID INT=0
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
  --AND ((@CandidateID = 0          
  --AND 1 = 1)          
  --OR (@CandidateID > 0          
  --AND TalentChannelID = @TalentChannelID))          
        
     
  DECLARE @query NVARCHAR(MAX);        
        
  DECLARE @Result INT = 0        
  DECLARE @StoredProcedureName VARCHAR(150) = 'Usp_SC_LinkedServer_GetAll_RequirementOrder_Category'        
        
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
           EXEC [' + @LinkedServerName + '].' + @DatabaseName + '.dbo.Usp_SC_LinkedServer_GetAll_RequirementOrder_Category               
             @Keywords = ' + ISNULL('N''' + @Keywords + '''', 'NULL') + ',              
             @CountryName =' + ISNULL('N''' + @CountryName + '''', 'NULL') + ',              
             @CityIDs = ' + ISNULL('N''' + @CityIDs + '''', 'NULL') + ',              
             @StateIDs =' + ISNULL('N''' + @StateIDs + '''', 'NULL') + ',                        
             @ZipCodeIds = ' + ISNULL('N''' + @ZipCodeIds + '''', 'NULL') + ',              
             @ClientID = ' + CAST(@ClientID AS NVARCHAR(20))+ ',  
			 @CompanyID = ' + CAST(@CompanyID AS NVARCHAR(20)) + ',  
			 @RegionName = '+ ISNULL('N''' + @RegionName + '''', 'NULL');
			
        
     INSERT INTO #BasicTemp (TitleText        
     , [Count], Icon)        
     EXEC sp_executesql @query;        
        
    END        
   END        
   ELSE        
   BEGIN        
    IF (@Result = 1)        
    BEGIN        
     SET @query = '              
             EXEC [' + @LinkedServerName + '].' + @DatabaseName + '.dbo.Usp_SC_LinkedServer_GetAll_RequirementOrder_Category               
               @Keywords = ' + ISNULL('N''' + @Keywords + '''', 'NULL') + ',              
               @CountryName =' + ISNULL('N''' + @CountryName + '''', 'NULL') + ',              
               @CityIDs = ' + ISNULL('N''' + @CityIDs + '''', 'NULL') + ',              
               @StateIDs =' + ISNULL('N''' + @StateIDs + '''', 'NULL') + ',                        
               @ZipCodeIds = ' + ISNULL('N''' + @ZipCodeIds + '''', 'NULL') + ',              
			   @ClientID = ' + CAST(@ClientID AS NVARCHAR(20))+ ',  
			   @CompanyID = ' + CAST(@CompanyID AS NVARCHAR(20)) + ',  
			   @RegionName = '+ ISNULL('N''' + @RegionName + '''', 'NULL');;
        
     INSERT INTO #BasicTemp (TitleText        
     , [Count], Icon)        
     EXEC sp_executesql @query;        
        
    END        
   END        
  END        
        
  SET @Min = @Min + 1        
  END        
  SELECT        
   TitleText AS Label        
     ,SUM([Count]) AS [Count]        
     ,Icon        
  FROM #BasicTemp        
  GROUP BY TitleText        
    ,Icon        
  DROP TABLE #BasicTemp        
  DROP TABLE #tmpChannel        
  SET NOCOUNT OFF;        
 END TRY        
 BEGIN CATCH        
  EXEC uspErrorHandling;        
 END CATCH;        
END

GO

