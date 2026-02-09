  
      
CREATE PROCEDURE [dbo].[Usp_SC_GetAll_RequirementOrder_Test]    
 ----=============================================    
 ----Author:  Suchit Khunt    
 ----Create date: 31-03-2022    
 ----Description: Get My Job Orders    
 --Update History----===============================    
 --Name : Aravindhan    
 --Date : 22-June-2022    
 --Desc : Included RequirementCode free text search     
/*    
 EXEC Usp_SC_GetAll_RequirementOrder_Test     
  @PageNo= 1,    
  @PageSize = 10,      
  @OrderBy= 'Date',    
  @SortBy = 'STATUS',    
  @ClientID = 254,    
  @StatusNames= null, --TBL: StatusMaster    
  @DepartmentNames = NULL, --TBL: RequirementMaster    
  @CityNames = NULL, --TBL: CityMaster    
  @Skills = NULL, --TBL: RequirementSkill    
  @CategoryNames = NULL, --TBL: RequirementMaster    
  @FreeTextSearch= NULL,    
  @MinLAI = 0,    
  @MinJAI = 0,    
  @Miles = 0,    
  @ZipCode = NULL,    
  @TalentChannelID = 2,    
  @StateNames = NULL,    
  @ZipcodeNames = NULL,    
  @RemoteTypes = NULL    
  ,@CountPanel =0
    
    EXEC Usp_SC_GetAll_RequirementOrder     
  @ClientID = 110,     
  @Skills = '',     
  @TalentChannelID  = 3    
    
    
  EXEC SourceProsAbled.SourcePros.[dbo].[Usp_SC_GetAll_RequirementOrder]    
     @PageNo=1    ,    
     @PageSize=100   ,    
     @OrderBy='requirementID',    
     @SortBy='DESC',    
     @ClientID=110       
         
    
    
 EXEC Usp_SC_GetAll_RequirementOrder     
  @ClientID = 110,     
  @Skills = '.net'     
    
 EXEC Usp_SC_GetAll_RequirementOrder     
  @ClientID = 110,     
  @TalentChannelID = '2',    
  @OrderBy = 'Location',    
  @SortBy = 'ASC',    
  @FreeTextSearch = 'COM-RCI-348'    
     
 EXEC Usp_SC_GetAll_RequirementOrder     
  @ClientID = 110,     
  @Miles = 5,    
  @ZipCode = '12345'     
    
 EXEC Usp_SC_GetAll_RequirementOrder     
  @ClientID = 110,     
  @TalentChannelID = '2',    
  @MinJAI = 75    
     
 -- Updated By: Haresh Kyada    
 -- Date   : 05/05/2022    
 --Desc : Add JobPostTxn table for check requirement post and view score filter      
*/    
    
/* History =============================================    
 Author   Date   Description    
 Suchit   11-05-2022  Left Outer Join on Single Records for Job Collection    
 Suchit   21-06-2022  Order by filter added    
*/    
-- =============================================     
    
--DECLARE     
@PageNo AS INT = 1,    
@PageSize AS INT = 10,      
@OrderBy AS VARCHAR(250) = NULL,    
@SortBy AS VARCHAR(10) = NULL,    
@ClientID AS INT = NULL, --TBL: RequirementMaster    
@StatusNames AS VARCHAR(2000) = NULL, --TBL: StatusMaster    
@DepartmentNames AS VARCHAR(2000) = NULL, --TBL: RequirementMaster    
@CityNames AS VARCHAR(2000) = NULL, --TBL: CityMaster    
@Skills AS VARCHAR(MAX) = NULL, --TBL: RequirementSkill    
@CategoryNames AS VARCHAR(2000) = NULL, --TBL: RequirementMaster    
@FreeTextSearch AS VARCHAR(2000) = NULL,    
@MinLAI AS INT = 0,    
@MinJAI AS INT = 0,    
@Miles AS INT = 0,    
@ZipCode AS VARCHAR(20) = NULL,    
@TalentChannelID INT  = 0,    
@StateNames AS VARCHAR(2000) = NULL,    
@ZipcodeNames AS VARCHAR(2000) = NULL,    
@RemoteTypes AS VARCHAR(2000) = NULL,    
@CountPanel INT = 0    

AS    
BEGIN    
 BEGIN TRY    
   SET NOCOUNT ON;    
    
     DECLARE @FirstRecord INT = (@PageNo - 1) * @PageSize;    
  DECLARE @Db varchar(50) = NULL    
  IF @FreeTextSearch is null OR @FreeTextSearch = ''    
   BEGIN    
    SET @FreeTextSearch  = '""'    
   END    
     

    
 
    DECLARE @CompanyID INT  = 1;
	IF @TalentChannelID > 0    
		BEGIN    
			-- ADDED THIS CONDITION TO change into CompanyID 
			IF @TalentChannelID = 2
				SET @CompanyID = 14
			ELSE IF @TalentChannelID = 3
				SET @CompanyID = 1; 

			SELECT @Db = DatabaseName 
			FROM TalentChannel WITH (NOLOCK) 
			WHERE TalentChannelID = @TalentChannelID;    
		END

     
  DECLARE @SPRequirements Table (ID int,    
   RequirementID INT ,    
   RequirementCode VARCHAR(100) ,    
   RequirementJobDescription VARCHAR(Max),    
   JobTitleText  VARCHAR(250),     
   CreatedDate Datetime,    
   StatusName  VARCHAR(50),     
   RequirementAddress  VARCHAR(250),    
   EAIScore decimal(5,2),     
   JAIScore decimal(5,2),     
   LAIScore decimal(5,2),    
   QualifiedSubmissionsSA  INT  ,     
   PotentialMatchesSA INT,      
   QualifiedSubmissionsSP  INT  ,     
   PotentialMatchesSP INT,        
   TotalCount INT,     
   TalentChannelText VARCHAR(250),    
   DepartmentName VARCHAR(250),     
   CategoryName VARCHAR(250),    
   JobCollectionID INT,    
   ScannedViewJobID INT,TalentChannelID int)         
       
  IF UPPER(@Db) = 'SOURCEABLED' OR @Db is null  
  --IF @CompanyID = 14 OR @CompanyID = 0
  
  BEGIN    
     print 'SOURCEABLED'
       
   DECLARE @TempSPRequirements Table (ID int,    
    RequirementID INT ,    
    RequirementCode VARCHAR(100) ,    
    RequirementJobDescription VARCHAR(Max),    
    JobTitleText  VARCHAR(250),     
    CreatedDate Datetime,    
    StatusName  VARCHAR(50),     
    RequirementAddress  VARCHAR(250),    
    EAIScore decimal(5,2),     
    JAIScore decimal(5,2),     
    LAIScore decimal(5,2),    
    QualifiedSubmissionsSA  INT  ,     
     PotentialMatchesSA INT,      
    QualifiedSubmissionsSP  INT  ,     
     PotentialMatchesSP INT,        
    TotalCount INT,     
    TalentChannelText VARCHAR(250),    
    DepartmentName VARCHAR(250),     
    CategoryName VARCHAR(250),    
    JobCollectionID INT,    
    ScannedViewJobID INT,TalentChannelID int)    
    
   INSERT INTO @TempSPRequirements  (ID,    
    RequirementID  ,    
    RequirementCode  ,    
    RequirementJobDescription  ,    
    JobTitleText  ,     
    CreatedDate  ,    
    StatusName  ,     
    RequirementAddress  ,    
    EAIScore ,     
    JAIScore  ,     
    LAIScore  ,    
    QualifiedSubmissionsSA  ,     
     PotentialMatchesSA ,     
    QualifiedSubmissionsSP  ,     
     PotentialMatchesSP ,       
    TotalCount,    
    TalentChannelText,    
    DepartmentName,    
    CategoryName,    
    JobCollectionID,    
    ScannedViewJobID,TalentChannelID)    
   --EXEC SourceAbled.[dbo].[Usp_SC_GetAll_RequirementOrder]    
   EXEC [Usp_SC_GetAll_RequirementOrder_SA]    
     @PageNo,    
     @PageSize,    
     @OrderBy,    
     @SortBy,    
     @ClientID,    
     @StatusNames,    
     @DepartmentNames,    
     @CityNames,    
     @Skills,    
     @CategoryNames,    
     @FreeTextSearch,    
     @MinLAI,    
     @MinJAI,    
     @Miles,    
     @ZipCode,    
  --@TalentChannelID,  
     @StateNames,    
     @ZipcodeNames,    
     @RemoteTypes,    
     @CountPanel,
	 @CompanyID = 14
    
    
    
    INSERT INTO @SPRequirements  (ID,    
    RequirementID  ,    
    RequirementCode  ,    
    RequirementJobDescription  ,    
    JobTitleText  ,     
    CreatedDate  ,    
    StatusName  ,     
    RequirementAddress  ,    
    EAIScore ,     
    JAIScore  ,     
    LAIScore  ,    
    QualifiedSubmissionsSA  ,     
     PotentialMatchesSA ,     
    QualifiedSubmissionsSP  ,     
     PotentialMatchesSP ,       
    TotalCount,    
    TalentChannelText, DepartmentName, CategoryName, JobCollectionID, ScannedViewJobID,TalentChannelID )    
   (Select Tmp.ID,    
     tmp.RequirementID ,    
     tmp.RequirementCode,    
     tmp.RequirementJobDescription ,    
     tmp.JobTitleText,     
     tmp.CreatedDate,    
     tmp.StatusName,     
     tmp.RequirementAddress  ,     
     JCS.EAI,     
     tmp.JAIScore,    
     tmp.LAIScore,         
     tmp.QualifiedSubmissionsSA  ,     
      tmp.PotentialMatchesSA ,     
     tmp.QualifiedSubmissionsSP  ,     
      tmp.PotentialMatchesSP ,       
     tmp.TotalCount,    
     tmp.TalentChannelText,    
     tmp.DepartmentName,    
     tmp.CategoryName,     
     ScanView.JobCollectionID,    
     ISNULL(ScanView.ScannedViewJobID, 0)  
  ,TalentChannelID  
  FROM     
     @TempSPRequirements tmp    
     LEFT OUTER JOIN (    
      SELECT RCT.RequirementID,MAX(ScannedViewJobID) AS ScannedViewJobID,RCT.JobcollectionID    
      FROM JobPostTxn RCT WITH (NOLOCK)     
      LEFT JOIN ScannedViewJob SVJ WITH (NOLOCK)    
       ON SVJ.JobCollectionID = RCT.JobCollectionID     
      WHERE RCT.TalentChannelID = 3 --SourcePros Channal    
      GROUP BY RCT.RequirementID,RCT.JobcollectionID    
     ) ScanView ON ScanView.RequirementID = tmp.RequirementID      
     LEFT OUTER JOIN ScannedViewJob SVJ WITH (NOLOCK) ON SVJ.ScannedViewJobID = ScanView.ScannedViewJobID    
     LEFT OUTER JOIN JobCollectionScore JCS WITH (NOLOCK) ON JCS.JobCollectionID = ScanView.JobcollectionID    
          
    );    
   IF @Db IS NOT NULL    
   BEGIN    
   --SELECT 'SPV15 Return'    
        
    Select RequirementID  ,    
     RequirementCode  ,    
     RequirementJobDescription  ,    
     JobTitleText  ,     
     CreatedDate  ,    
     StatusName  ,     
     RequirementAddress  ,    
     EAIScore ,     
     JAIScore  ,     
     LAIScore  ,    
     QualifiedSubmissionsSA  ,     
      PotentialMatchesSA ,     
     QualifiedSubmissionsSP  ,     
      PotentialMatchesSP ,       
     TotalCount , TalentChannelText, JobCollectionID, ScannedViewJobID,TalentChannelID FROM @SPRequirements    
    
    RETURN ;    
   END    
    
   IF @TalentChannelID=0     
    BEGIN    
     DECLARE @cntsp INT=0    
     SELECT @cntsp=COUNT(0) FROM @TempSPRequirements    
         
     IF @cntsp=0    
      BEGIN    
       INSERT INTO @TempSPRequirements  (ID,    
       RequirementID  ,    
       RequirementCode  ,    
       RequirementJobDescription  ,    
       JobTitleText  ,     
       CreatedDate  ,    
       StatusName  ,     
       RequirementAddress  ,    
       EAIScore ,     
       JAIScore  ,     
       LAIScore  ,    
       QualifiedSubmissionsSA  ,     
        PotentialMatchesSA ,     
       QualifiedSubmissionsSP  ,     
        PotentialMatchesSP ,       
       TotalCount,    
       TalentChannelText,    
       DepartmentName,    
       CategoryName,    
       JobCollectionID   
    ,ScannedViewJobID  
   ,TalentChannelID)    
      EXEC SourceAbled.[dbo].[Usp_SC_GetAll_RequirementOrder]    
        1,    
        1,    
        @OrderBy,    
        @SortBy,    
        @ClientID,    
        @StatusNames,    
        @DepartmentNames,    
        @CityNames,    
        @Skills,    
        @CategoryNames,    
        @FreeTextSearch,    
        @MinLAI,    
        @MinJAI,    
        @Miles,    
        @ZipCode,   
  @TalentChannelID,  
        @StateNames,    
        @ZipcodeNames,    
        @RemoteTypes,    
        @CountPanel    
      END    
    END    
  END    
    
    
-----------Select 'Start SA'     
    
  DECLARE @RequirementSearch TABLE (ID int , RequirementID INT)    
  DECLARE @RequirementSearchIDs TABLE (ID int, RequirementID INT)    
  DECLARE @FinalRequirementSearch TABLE (RequirementID INT, CNT INT)    
  DECLARE @Cnt int = 1;    
    
---------------------- Client Wise Search ------------    
  IF @ClientID IS NOT NULL AND @ClientID <> 0    
  BEGIN     
   INSERT INTO @RequirementSearch (ID, RequirementID)    
    SELECT     
     @Cnt, RM.RequirementID    
    FROM RequirementMaster RM WITH (NOLOCK)    
    LEFT JOIN ClientMaster CM WITH (NOLOCK) ON CM.ClientID = RM.ClientID    
     WHERE RM.ClientID = @ClientID     
  END;    
--------------------------- END ----------------------    
    
---------------------- Status Wise Search ------------    
  IF @StatusNames IS NOT NULL AND @StatusNames <> ''    
  BEGIN    
   SET @Cnt = @Cnt + 1    
   INSERT INTO @RequirementSearch (ID, RequirementID)    
    SELECT @Cnt, RM.RequirementID     
    FROM RequirementMaster RM WITH (NOLOCK)        
    INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID    
    INNER JOIN StatusMaster SM WITH(NOLOCK) ON SM.StatusId = RST.StatusID    
     WHERE SM.StatusName IN (SELECT Data FROM dbo.Udf_SC_Split(@StatusNames,','))    
     AND EXISTS    
      (    
        SELECT 1    
        FROM @RequirementSearch T    
        WHERE T.RequirementID = rm.RequirementID    
      )               
  END;      
--------------------------- END ----------------------    
    
---------------------- Department Wise Search --------    
  IF @DepartmentNames IS NOT NULL AND @DepartmentNames <> ''    
  BEGIN    
   SET @Cnt = @Cnt + 1    
   INSERT INTO @RequirementSearch (ID, RequirementID)    
    SELECT @Cnt, RM.RequirementID     
    FROM RequirementMaster RM WITH (NOLOCK)     
     INNER JOIN DepartmentMaster DM  WITH (NOLOCK) ON DM.DepartmentID = RM.DepartmentID     
     WHERE DM.DepartmentName IN (SELECT data FROM dbo.Udf_SC_Split(@DepartmentNames,','))    
     AND EXISTS    
      (    
        SELECT 1    
        FROM @RequirementSearch t    
        WHERE t.RequirementID = rm.RequirementID    
      )               
  END;    
--------------------------- END ----------------------    
    
---------------------- Remote Type Wise Search -------    
  IF @RemoteTypes IS NOT NULL AND @RemoteTypes <> ''    
  BEGIN    
   SET @Cnt = @Cnt + 1    
   INSERT INTO @RequirementSearch (ID, RequirementID)    
    SELECT @Cnt, RM.RequirementID     
    FROM RequirementMaster RM WITH (NOLOCK)     
     INNER JOIN RemoteOptionTypeMaster ROTM WITH (NOLOCK) ON ROTM.RemoteOptionTypeID = RM.RemoteOptionTypeID     
     WHERE ROTM.DisplayCaption IN (SELECT data FROM dbo.Udf_SC_Split(@RemoteTypes,','))    
     AND EXISTS    
      (    
        SELECT 1    
        FROM @RequirementSearch t    
        WHERE t.RequirementID = rm.RequirementID    
      )               
  END;      
--------------------------- END ----------------------    
    
---------------------- City Wise Search --------------    
  IF @CityNames IS NOT NULL AND @CityNames <> ''    
  BEGIN    
   SET @Cnt = @Cnt + 1    
   INSERT INTO @RequirementSearch (ID, RequirementID)    
    SELECT @Cnt, RM.RequirementID     
    FROM RequirementMaster RM WITH (NOLOCK)    
     LEFT OUTER JOIN RequirementLocation RL WITH (NOLOCK)    
      ON RM.RequirementID = RL.RequirementID    
     LEFT OUTER JOIN AddressMASter AM WITH (NOLOCK)    
      ON RL.AddressID = AM.AddressID    
     LEFT OUTER JOIN ZIPCodeMASter ZCM WITH (NOLOCK)    
      ON AM.ZIPCodeID = ZCM.ZIPCodeID    
     LEFT OUTER JOIN CityMaster CM WITH (NOLOCK)    
      ON CM.CityID = ZCM.CityID     
     LEFT OUTER JOIN StateMaster SM WITH (NOLOCK)    
      ON SM.StateID = CM.StateID    
     WHERE CM.CityName IN (SELECT Data FROM dbo.Udf_SC_Split(@CityNames,','))    
     AND EXISTS    
      (    
        SELECT 1    
        FROM @RequirementSearch t1    
        WHERE t1.RequirementID = rm.RequirementID    
      )               
  END;      
--------------------------- END ----------------------    
    
---------------------- State Wise Search --------------    
  IF @StateNames IS NOT NULL AND @StateNames <> ''    
  BEGIN    
   SET @Cnt = @Cnt + 1    
   INSERT INTO @RequirementSearch (ID, RequirementID)    
    SELECT @Cnt, RM.RequirementID     
    FROM RequirementMaster RM WITH (NOLOCK)    
     LEFT OUTER JOIN RequirementLocation RL WITH (NOLOCK)    
      ON RM.RequirementID = RL.RequirementID    
     LEFT OUTER JOIN AddressMASter AM WITH (NOLOCK)    
      ON RL.AddressID = AM.AddressID    
     LEFT OUTER JOIN ZIPCodeMaster ZCM WITH (NOLOCK)    
      ON AM.ZIPCodeID = ZCM.ZIPCodeID    
     LEFT OUTER JOIN CityMaster CM WITH (NOLOCK)    
      ON CM.CityID = ZCM.CityID     
     LEFT OUTER JOIN StateMaster SM WITH (NOLOCK)    
      ON SM.StateID = CM.StateID    
     WHERE SM.StateName IN (SELECT Data FROM dbo.Udf_SC_Split(@StateNames,','))    
     AND EXISTS    
      (    
        SELECT 1    
        FROM @RequirementSearch t1    
        WHERE t1.RequirementID = rm.RequirementID    
      )               
  END;      
--------------------------- END ----------------------    
    
---------------------- Zipcode Wise Search -----------    
  IF @ZipcodeNames IS NOT NULL AND @ZipcodeNames <> ''    
  BEGIN    
   SET @Cnt = @Cnt + 1    
   INSERT INTO @RequirementSearch (ID, RequirementID)    
    SELECT @Cnt, RM.RequirementID     
    FROM RequirementMaster RM WITH (NOLOCK)    
     LEFT OUTER JOIN RequirementLocation RL WITH (NOLOCK)    
      ON RM.RequirementID = RL.RequirementID    
     LEFT OUTER JOIN AddressMASter AM WITH (NOLOCK)    
      ON RL.AddressID = AM.AddressID    
     LEFT OUTER JOIN ZIPCodeMaster ZCM WITH (NOLOCK)    
      ON AM.ZIPCodeID = ZCM.ZIPCodeID    
     LEFT OUTER JOIN CityMaster CM WITH (NOLOCK)    
      ON CM.CityID = ZCM.CityID     
     LEFT OUTER JOIN StateMaster SM WITH (NOLOCK)    
      ON SM.StateID = CM.StateID    
     WHERE ZCM.ZIPCode IN (SELECT Data FROM dbo.Udf_SC_Split(@ZipcodeNames,','))    
     AND EXISTS    
      (    
        SELECT 1    
        FROM @RequirementSearch t1    
        WHERE t1.RequirementID = rm.RequirementID    
      )               
  END;      
--------------------------- END ----------------------    
    
---------------------- Skill Wise Search -------------    
  IF @Skills IS NOT NULL AND @Skills <> ''    
  BEGIN    
   SET @Cnt = @Cnt + 1    
   INSERT INTO @RequirementSearch (ID, RequirementID)    
   SELECT @Cnt, RM.RequirementID     
    FROM RequirementMaster RM WITH (NOLOCK)        
    LEFT OUTER JOIN RequirementSkill RS WITH (NOLOCK) ON RS.RequirementID = RM.RequirementID     
     WHERE (RS.MandatorySkill1 IN (SELECT data FROM dbo.Udf_SC_Split(@Skills,','))    
     OR RS.MandatorySkill2 IN (SELECT data FROM dbo.Udf_SC_Split(@Skills,','))    
     OR RS.MandatorySkill3 IN (SELECT data FROM dbo.Udf_SC_Split(@Skills,','))    
     OR RS.MandatorySkill4 IN (SELECT data FROM dbo.Udf_SC_Split(@Skills,',')))    
     AND EXISTS    
      (    
        SELECT 1    
        FROM @RequirementSearch t2    
        WHERE t2.RequirementID = rm.RequirementID    
      )               
  END;    
--------------------------- END ----------------------    
    
-------------------  Search String -------------------------------------    
    
  IF @FreeTextSearch != '""'     
  BEGIN    
   SET @Cnt = @Cnt + 1    
   INSERT INTO @RequirementSearch (ID, RequirementID)    
   SELECT @Cnt, RM.RequirementID     
    FROM RequirementMaster RM WITH (NOLOCK)     
    INNER JOIN JobTitleMaster JTM WITH(NOLOCK) ON RM.JobtitleId = JTM.JobTitleID    
    Where Contains(JTM.JobTitleText , @FreeTextSearch)    
    AND EXISTS    
      (    
        SELECT 1    
        FROM @RequirementSearch t2    
        WHERE t2.RequirementID = rm.RequirementID    
      )      
    UNION     
    
    SELECT @Cnt, RM.RequirementID     
    FROM RequirementMaster RM WITH (NOLOCK)     
    Where Contains(RM.RequirementJobDescription, @FreeTextSearch)    
    AND EXISTS    
      (    
        SELECT 1    
        FROM @RequirementSearch t2    
        WHERE t2.RequirementID = rm.RequirementID    
      )     
   UNION    
    
    SELECT @Cnt, RM.RequirementID     
    FROM RequirementMaster RM WITH (NOLOCK)     
    Where Contains(RM.RequirementCode, @FreeTextSearch)    
    AND EXISTS    
      (    
        SELECT 1    
        FROM @RequirementSearch t2    
        WHERE t2.RequirementID = rm.RequirementID    
      )      
  END    
--------------END  -------------------------------------------    
    
    
---------------------- Category Wise Search ----------    
  IF @CategoryNames IS NOT NULL AND @CategoryNames <> ''    
  BEGIN    
   SET @Cnt = @Cnt + 1    
   INSERT INTO @RequirementSearch (ID, RequirementID)    
   SELECT @Cnt, RM.RequirementID     
    FROM RequirementMaster RM WITH (NOLOCK)     
     INNER JOIN CategoryMaster CTM WITH (NOLOCK) ON CTM.CategoryID = RM.CategoryID    
     WHERE CTM.CategoryName IN (SELECT data FROM dbo.Udf_SC_Split(@CategoryNames,','))    
     AND EXISTS    
      (    
        SELECT 1    
        FROM @RequirementSearch t3    
        WHERE t3.RequirementID = rm.RequirementID    
      )               
  END;    
      
        
--------------------------- END ----------------------    
     
    
---------------------- Radius Wise Search ------------    
    
  DECLARE @HighLatitude FLOAT;    
  DECLARE @LowLatitude FLOAT;    
  DECLARE @HighLongitude FLOAT;    
  DECLARE @LowLongitude FLOAT;    
  DECLARE @StartLatitude FLOAT;    
  DECLARE @StartLongitude FLOAT;    
  DECLARE @LatitudeRange FLOAT;    
  DECLARE @LongitudeRange FLOAT;    
      
  SELECT    
   @StartLatitude = Latitude,    
      @StartLongitude = Longitude    
  FROM Zipcodemaster WITH (NOLOCK)    
  WHERE ZipCode = @ZipCode;    
      
  SET @LongitudeRange = @Miles / (((COS(@StartLatitude * PI() / 180) * 6076.0) / 5280.0) * 60);    
  SET @LatitudeRange = @Miles / 69.045454545454545454545454545455;    
  SET @HighLatitude = @StartLatitude + SQRT(@Miles * @Miles / 4766.8999155991);    
  SET @LowLatitude = 2 * @StartLatitude - @HighLatitude;    
  SET @HighLongitude = @StartLongitude + SQRT(@Miles * @Miles / (4784.39411916406 * COS(2 * @StartLatitude / 114.591559026165) * COS(2 * @StartLatitude / 114.591559026165)));    
  SET @LowLongitude = 2 * @StartLongitude - @HighLongitude;    
    
  IF @Miles IS NOT NULL AND @Miles <> 0 AND @ZipCode IS NOT NULL AND @ZipCode <> ''     
  BEGIN    
   SET @Cnt = @Cnt + 1    
   INSERT INTO @RequirementSearch (ID, RequirementID)    
   SELECT @Cnt, RM.RequirementID     
    FROM RequirementMaster RM WITH (NOLOCK)        
    LEFT OUTER JOIN RequirementLocation RL WITH (NOLOCK)    
     ON RM.RequirementID = RL.RequirementID    
    LEFT OUTER JOIN AddressMASter AM WITH (NOLOCK)    
     ON RL.AddressID = AM.AddressID    
    LEFT OUTER JOIN ZIPCodeMASter ZCM WITH (NOLOCK)    
     ON AM.ZIPCodeID = ZCM.ZIPCodeID    
    LEFT OUTER JOIN CityMaster CM WITH (NOLOCK)    
     ON CM.CityID = ZCM.CityID    
    LEFT OUTER JOIN StateMaster SM WITH (NOLOCK)    
     ON SM.StateID = CM.StateID    
    WHERE (ZCM.Longitude BETWEEN @LowLongitude AND @HighLongitude    
    AND ZCM.Latitude BETWEEN @LowLatitude AND @HighLatitude)    
    AND EXISTS    
      (    
        SELECT 1    
        FROM @RequirementSearch t4    
        WHERE t4.RequirementID = RM.RequirementID    
      );        
  END;    
--------------------------- END ------------------------    
     
     
    
---------------------- Minimum JAI Wise Search ----------    
  IF @MinJAI IS NOT NULL AND @MinJAI <> 0    
  BEGIN    
   SET @Cnt = @Cnt + 1    
   INSERT INTO @RequirementSearch (ID, RequirementID)    
   SELECT @Cnt, RM.RequirementID     
    FROM RequirementMaster RM WITH (NOLOCK)     
     LEFT OUTER JOIN JobPostTxn RCT WITH (NOLOCK) ON RCT.RequirementID = RM.RequirementID AND RCT.TalentChannelID=@TalentChannelID    
     LEFT OUTER JOIN ScannedViewJob SVJ WITH (NOLOCK) ON SVJ.JobcollectionID = RCT.JobcollectionID    
     LEFT OUTER JOIN JobCollectionScore JCS WITH (NOLOCK) ON JCS.JobCollectionID = RCT.JobcollectionID    
    WHERE JCS.PAI IS NOT NULL AND ROUND(JCS.PAI, 2)  >= @MinJAI    
    AND EXISTS    
     (    
       SELECT 1    
       FROM @RequirementSearch t5    
       WHERE t5.RequirementID = rm.RequirementID    
     )               
  END;       
--------------------------- END ----------------------    
    
 /*    
 EXEC Usp_SC_GetAll_RequirementOrder     
 @ClientID = 110,     
 @TalentChannelID = '2',    
 @MinLAI = 0    
 */    
    
---------------------- Minimum LAI Wise Search ----------    
  IF @MinLAI IS NOT NULL AND @MinLAI <> 0    
  BEGIN    
   SET @Cnt = @Cnt + 1    
   INSERT INTO @RequirementSearch (ID, RequirementID)    
   SELECT @Cnt, RM.RequirementID     
    FROM RequirementMaster RM WITH (NOLOCK)     
     LEFT OUTER JOIN JobPostTxn RCT WITH (NOLOCK) ON RCT.RequirementID = RM.RequirementID AND RCT.TalentChannelID=@TalentChannelID    
     LEFT OUTER JOIN ScannedViewJob SVJ WITH (NOLOCK) ON SVJ.JobcollectionID = RCT.JobcollectionID    
     LEFT OUTER JOIN JobCollectionScore JCS WITH (NOLOCK) ON JCS.JobCollectionID = RCT.JobcollectionID    
    WHERE JCS.LAI IS NOT NULL AND ROUND(JCS.LAI, 2)  >= @MinLAI    
    AND EXISTS    
     (    
       SELECT 1    
       FROM @RequirementSearch t5    
       WHERE t5.RequirementID = rm.RequirementID    
     )               
  END;       
--------------------------- END ----------------------    
    
----------------------Search Based On Count Panel on Topbar----------    
  IF @CountPanel>0    
  BEGIN    
   print 'cnt:'+ str(@cnt)    
       
   SET @Cnt = @Cnt + 1    
   IF(@CountPanel=1)--All Open    
    BEGIN    
     INSERT INTO @RequirementSearch (ID, RequirementID)    
     SELECT @Cnt, RM.RequirementID     
      FROM @RequirementSearch RM     
       INNER JOIN RequirementStatusTxn RST WITH (NOLOCK)     
        ON RST.RequirementID = RM.RequirementID    
      WHERE RST.StatusID=1          
    END    
   ELSE IF(@CountPanel=4)--All Closed    
    BEGIN    
     INSERT INTO @RequirementSearch (ID, RequirementID)    
     SELECT @Cnt, RM.RequirementID     
      FROM @RequirementSearch RM     
       INNER JOIN RequirementStatusTxn RST WITH (NOLOCK)     
        ON RST.RequirementID = RM.RequirementID    
      WHERE RST.StatusID=2          
    END    
   ELSE IF(@CountPanel=2)--All Offer Received    
    BEGIN    
     INSERT INTO @RequirementSearch (ID, RequirementID)    
     SELECT @Cnt, RM.RequirementID     
      FROM @RequirementSearch RM      
      INNER JOIN Selection S WITH (NOLOCK) ON S.RequirementID = RM.RequirementID    
      INNER JOIN SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID    
      INNER JOIN MultipleSelection MS WITH (NOLOCK) ON Ms.SelectionID = SS.SelectionID AND ss.ActionID = Ms.ActionTaken    
      WHERE MS.ActionTaken=6          
    END    
   ELSE IF(@CountPanel=3)--All Offer Accepted    
    BEGIN    
     INSERT INTO @RequirementSearch (ID, RequirementID)    
     SELECT @Cnt, RM.RequirementID     
      FROM @RequirementSearch RM      
      INNER JOIN Selection S WITH (NOLOCK) ON S.RequirementID = RM.RequirementID    
      INNER JOIN SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID    
      INNER JOIN MultipleSelection MS WITH (NOLOCK) ON Ms.SelectionID = SS.SelectionID AND ss.ActionID = Ms.ActionTaken    
      WHERE  MS.ActionTaken=7          
    END    
        
  END;       
--------------------------- END ----------------------    
    
    
    
  ;WITH ReqIDs  AS     
     (    
      SELECT ROW_NUMBER() OVER(PARTITION BY tt.RequirementID ORDER BY tt.RequirementID) RN,     
      tt.RequirementID     
      FROM @RequirementSearch tt    
     )     
    INSERT INTO @FinalRequirementSearch(RequirementID, CNT)    
    SELECT ttt.RequirementID,rn    
    FROM ReqIDs  ttt     
  WHERE rn = @cnt     
    
  DECLARE @TotalSA INT=0    
  DECLARE @TotalSP INT=0    
  DECLARE @Total INT=0    
    
  SELECT  @TotalSA =Count(0) FROM  @FinalRequirementSearch    
    
  SELECT  @TotalSP =ISNULL(MAX(Totalcount),0) FROM  @SPRequirements    
      
  IF @TotalSP=0    
   BEGIN    
    SELECT @TotalSP=ISNULL(MAX(Totalcount),0) FROM  @TempSPRequirements    
    --SET @FirstRecord=@FirstRecord+@TotalSP    
    --SET @PageSize=(@PageSize*@PageNo)+@TotalSP    
   END    
  --ELSE     
  -- BEGIN    
  --  SET @PageSize=(@PageSize*@PageNo)    
  -- END    
    
  SELECT @Total =ISNULL(@TotalSA,0)+ISNULL(@TotalSP,0)    
    
  print 'total sa:'+str(@TotalSA)    
  print 'total sp:'+str(@TotalSP)    
  print 'total:'+str(@total)    
    
    
  ;WITH JobOrder  as (    
  SELECT     
   Row_number()over(order by RM.RequirementID asc)+@TotalSP as RowNums,    
   RM.RequirementID,    
      --(SELECT RequirementCode_Display FROM UDF_SC_GetRangamJobReqNo(@ClientID)) RequirementCode,    
    RM.RequirementCode,    
   RM.RequirementJobDescription,    
   JT.JobTitleText,     
   RD.CreatedDate,    
   ST.StatusName,     
   RequirementAddress = COALESCE(CM.CityName+', ', '') + COALESCE(SM.StateName+' ', ''),    
      EAIScore = JCS.EAI,     
   --JAIScore = JCS.PAI,     
   --LAIScore =JCS.LAI,    
   JAIScore = RI.AAI,    
   LAIScore = RI.TAI,    
   QualifiedSubmissionsSA = ISNULL((SELECT SUM(TotalSubmission)    
         FROM vw_SC_TotalSubmission TSubmission WITH (NOLOCK)    
        WHERE TSubmission.RequirementID = RM.RequirementID), 0),     
    PotentialMatchesSA = ISNULL((SELECT COUNT(CD.CandidateID)     
         FROM ResumeMatch RSM WITH (NOLOCK)    
         INNER JOIN CandidateMaster CD WITH (NOLOCK) ON RSM.CandidateID =CD.CandidateID    
        WHERE RSM.RequirementID = RM.RequirementID    
        GROUP BY RSM.RequirementID),0),      
      QualifiedSubmissionsSP = 0,    
   PotentialMatchesSP = 0,    
   1 AS TotalCount,    
   'SourceAbled' as TalentChannelText    
   ,DM.DepartmentName, CATM.CategoryName    
   ,JobCollectionID = ISNULL(ScanView.JobCollectionID, 0)    
   ,ScannedViewJobID = ISNULL(ScanView.ScannedViewJobID, 0)  
  ,3 as TalentChannelID  
  FROM    
   @FinalRequirementSearch RS     
   INNER JOIN RequirementMaster RM WITH(NOLOCK) ON RS.RequirementID = RM.RequirementID   AND RM.CompanyID = @CompanyID -- Changes mad eto include companyID 
   LEFT OUTER JOIN JobTitleMaster JT WITH (NOLOCK) ON RM.JobTitleID = JT.JobTitleID    
   LEFT OUTER JOIN JobTypeMaster JTM WITH (NOLOCK) ON RM.JobTypeID = JTM.JobTypeID    
   LEFT OUTER JOIN RequirementDates RD WITH (NOLOCK) ON RD.RequirementID = RM.RequirementID    
   LEFT OUTER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID    
   LEFT OUTER JOIN StatusMaster ST WITH (NOLOCK) ON RST.StatusID = ST.StatusID     
   LEFT OUTER JOIN DepartmentMaster DM WITH (NOLOCK) ON DM.DepartmentID = RM.DepartmentID    
   LEFT OUTER JOIN RequirementLocation RL WITH (NOLOCK) ON RM.RequirementID = RL.RequirementID     
   LEFT OUTER JOIN AddressMaSter AM WITH (NOLOCK) ON RL.AddressID = AM.AddressID    
   LEFT OUTER JOIN ZIPCodeMaSter ZCM WITH (NOLOCK) ON AM.ZIPCodeID = ZCM.ZIPCodeID    
   LEFT OUTER JOIN CityMaSter CM WITH (NOLOCK) ON ZCM.CityID = CM.CityID    
   LEFT OUTER JOIN StateMaSter SM WITH (NOLOCK) ON CM.StateID = SM.StateID    
   LEFT OUTER JOIN CategoryMaster CATM WITH (NOLOCK) ON CATM.CategoryID = RM.CategoryID    
          
   LEFT OUTER JOIN (    
    SELECT RCT.RequirementID,MAX(ScannedViewJobID) AS ScannedViewJobID,RCT.JobcollectionID    
    FROM JobPostTxn RCT WITH (NOLOCK)     
    LEFT JOIN ScannedViewJob SVJ WITH (NOLOCK)    
     ON SVJ.JobCollectionID = RCT.JobCollectionID     
    INNER JOIN @FinalRequirementSearch FRS ON FRS.RequirementID=RCT.RequirementID    
    WHERE RCT.TalentChannelID = @TalentChannelID             
    GROUP BY RCT.RequirementID,RCT.JobcollectionID    
   ) ScanView ON ScanView.RequirementID = RM.RequirementID      
   --LEFT OUTER JOIN (    
   -- SELECT MAX(JCS.JobcollectionID) AS JobcollectionID    
   -- FROM JobCollectionScore JCS WITH (NOLOCK)     
   -- GROUP BY JCS.JobcollectionID    
   --) TempJCS ON TempJCS.JobcollectionID = ScanView.JobcollectionID     
   --LEFT JOIN JobCollectionScore JCS WITH (NOLOCK) ON JCS.JobCollectionID = TempJCS.JobcollectionID    
   LEFT JOIN JobCollectionScore JCS WITH (NOLOCK) ON JCS.JobCollectionID = ScanView.JobcollectionID    
   LEFT OUTER JOIN RequirementIndicator RI WITH (NOLOCK) ON RI.RequirementID =RM.RequirementID    
  UNION ALL     
  Select SPR.ID as RowNums,SPR.RequirementID  ,    
     SPR.RequirementCode  ,    
     SPR.RequirementJobDescription  ,    
     SPR.JobTitleText  ,     
     SPR.CreatedDate  ,    
     SPR.StatusName  ,     
     SPR.RequirementAddress  ,    
     SPR.EAIScore ,     
     SPR.JAIScore  ,     
     SPR.LAIScore  ,    
     SPR.QualifiedSubmissionsSA  ,     
      SPR.PotentialMatchesSA ,    
     SPR.QualifiedSubmissionsSP  ,     
      SPR.PotentialMatchesSP ,        
     1 as TotalCount,    
     SPR.TalentChannelText,  
  SPR.DepartmentName,     
     SPR.CategoryName,    
     SPR.JobCollectionID,    
     SPR.ScannedViewJobID   
  ,SPR.TalentChannelID  
      FROM @SPRequirements SPR    
   )    
   ,TMP AS (    
        
    SELECT     
    Row_number()over(order by RequirementID asc)+@TotalSP as RowNum    
    ,* FROM JobOrder)    
    
    
 -- EXEC Usp_SC_GetAll_RequirementOrder @OrderBy = "Status", @SortBy = "ASC", @ClientID = 3, @PageSize = 50    
  Select RowNum,JO.RequirementID  ,    
     JO.RequirementCode  ,    
     JO.RequirementJobDescription  ,    
     JO.JobTitleText  ,     
     JO.CreatedDate  ,    
     JO.StatusName  ,     
     JO.RequirementAddress  ,    
     JO.EAIScore ,     
     JO.JAIScore  ,     
     JO.LAIScore  ,    
     JO.QualifiedSubmissionsSA  ,     
      JO.PotentialMatchesSA ,      
     JO.QualifiedSubmissionsSP  ,     
      JO.PotentialMatchesSP ,        
     @Total as  TotalCount,    
     JO.TalentChannelText ,    
     JO.JobCollectionID,    
     JO.ScannedViewJobID,    
  TalentChannelID  
     FROM TMP JO     
     --WHERE RowNums>@FirstRecord AND RowNums<=@PageSize+@FirstRecord    
   ORDER BY --RowNum ,/*, , Skill*/    
  
   CASE    
                WHEN @OrderBy = 'Date'    
                     AND (@SortBy = 'DESC')    
                THEN JO.CreatedDate    
            END DESC,    
   CASE    
                WHEN @OrderBy = 'Date'    
                     AND (@SortBy = 'ASC')    
                THEN JO.CreatedDate    
            END ASC,    
   CASE    
                WHEN @OrderBy = 'Status'    
                     AND (@SortBy = 'DESC')    
                THEN JO.StatusName    
            END DESC,    
   CASE    
                WHEN @OrderBy = 'Status'    
                     AND (@SortBy = 'ASC')    
                THEN JO.StatusName    
            END ASC,    
   CASE    
                WHEN @OrderBy = 'Location'    
                     AND (@SortBy = 'DESC')    
                THEN RequirementAddress    
            END DESC,    
   CASE    
                WHEN @OrderBy = 'Location'    
                     AND (@SortBy = 'ASC')    
                THEN RequirementAddress    
            END ASC,    
   CASE    
                WHEN @OrderBy = 'Department'    
                     AND (@SortBy = 'DESC')    
                THEN DepartmentName    
            END DESC,    
   CASE    
                WHEN @OrderBy = 'Department'    
                     AND (@SortBy = 'ASC')    
                THEN DepartmentName    
            END ASC,    
   CASE    
                WHEN @OrderBy = 'Category'    
                     AND (@SortBy = 'DESC')    
                THEN CategoryName    
            END DESC,    
   CASE    
                WHEN @OrderBy = 'Category'    
                     AND (@SortBy = 'ASC')    
                THEN CategoryName    
            END ASC,    
   CASE    
                WHEN @OrderBy = 'MinJAI'    
                     AND (@SortBy = 'DESC')    
                THEN JO.JAIScore    
            END DESC,    
   CASE    
                WHEN @OrderBy = 'MinJAI'    
                     AND (@SortBy = 'ASC')    
                THEN JO.JAIScore    
            END ASC,    
   CASE    
                WHEN @OrderBy = 'MinLAI'    
                     AND (@SortBy = 'DESC')    
                THEN JO.LAIScore    
            END DESC,    
   CASE    
                WHEN @OrderBy = 'MinLAI'    
                     AND (@SortBy = 'ASC')    
                THEN JO.LAIScore    
            END ASC    
  OFFSET @FirstRecord ROWS FETCH NEXT @PageSize ROWS ONLY    
        OPTION(RECOMPILE);    
    
     
   SET NOCOUNT OFF;    
 END TRY    
 BEGIN CATCH    
  EXEC uspErrorHandling;    
    END CATCH;    
END

GO

