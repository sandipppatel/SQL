  
    
    
    
CREATE PROCEDURE [Usp_SC_GetAll_Requirement_For_Submit]    
 ----=============================================    
--Author  : Haresh Kyada    
--Create date : 05 AUG 2022      
--Description : Get list of requirement for Submit     
--EXEC Usp_SC_GetAll_Requirement_For_Submit 110,    
@ClientID INT = 0    
,@StatusID INT=0    
,@JobTitle VARCHAR(MAX)=NULL    
,@RequirementID INT=0    
,@JobTypeID INT=0    
,@FilterByID int =NULL    
,@CityNames AS VARCHAR(1000) = NULL    
,@ZipCode AS VARCHAR(1000) = NULL    
,@CandidateID INT=0    
AS    
BEGIN    
 BEGIN TRY    
   SET NOCOUNT ON;    
    
-----------Select 'Start SA'     
    
    
  DECLARE @StartDate DATETIME    
  DECLARE @EndDate DATETIME    
    
  DECLARE @SPClientID INT=0    
  SELECT @SPClientID=@ClientID --FROM ClientAtsTxn WITH(NOLOCK) WHERE MappingClientID=@ClientID    
  --@FilterByID    
  --1-This Week    
  --      2-Last Week    
  --      3-This Month    
  --      4-Last Month    
  --      5-This Quarter    
  --      6-Last Quarter    
  --      7-This Year    
  --      8-Anytime    
  IF(@FilterByID=1)    
   BEGIN    
    SET @StartDate=DATEADD(dd, -(DATEPART(dw, getdate())-1), getdate())    
    SET @EndDate=DATEADD(dd, 7-(DATEPART(dw, getdate())), getdate())    
   END    
  ELSE IF(@FilterByID=2)    
   BEGIN    
    SET @StartDate=dateadd(day,-7,DATEADD(dd, -(DATEPART(dw, getdate())-1), getdate()))    
    SET @EndDate=dateadd(day,-7,DATEADD(dd, 7-(DATEPART(dw, getdate())), getdate()))     
   END    
  ELSE IF(@FilterByID=3)    
   BEGIN    
    SET @StartDate=DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE()) , 0)    
    SET @EndDate=DATEADD(SECOND, -1, DATEADD(MONTH, 1,  DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE()) , 0) ) )     
   END    
  ELSE IF(@FilterByID=4)    
   BEGIN    
    SET @StartDate=DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE())-1, 0)    
    SET @EndDate=DATEADD(MONTH, DATEDIFF(MONTH, -1, GETDATE())-1, -1)    
   END    
  ELSE IF(@FilterByID=5)    
   BEGIN    
    SET @StartDate=DATEADD(q, DATEDIFF(q, 0, GETDATE()), 0)     
    SET @EndDate=DATEADD(d, -1, DATEADD(q, DATEDIFF(q, 0, GETDATE()) + 1, 0))     
   END    
  ELSE IF(@FilterByID=6)    
   BEGIN    
    SET @StartDate=DATEADD(qq, DATEDIFF(qq, 0, GETDATE()) - 1, 0)    
    SET @EndDate=DATEADD(dd, -1, DATEADD(qq, DATEDIFF(qq, 0, GETDATE()), 0))    
   END    
  ELSE IF(@FilterByID=7)    
   BEGIN    
    SET @StartDate=DATEADD(yy, DATEDIFF(yy, 0, GETDATE()), 0)      
    SET @EndDate=DATEADD(yy, DATEDIFF(yy, 0, GETDATE()) + 1, -1)     
   END    
  ELSE IF(@FilterByID=8)    
   BEGIN    
    print 'anytime'    
   END    
    
  DECLARE @RequirementSearch TABLE (ID int , RequirementID INT)    
  DECLARE @RequirementSearchIDs TABLE (ID int, RequirementID INT)    
  DECLARE @FinalRequirementSearch TABLE (RequirementID INT, CNT INT)    
  DECLARE @Cnt int = 1;    
    
---------------------- Client Wise Search ------------    
  IF @ClientID IS NOT NULL AND @ClientID <> 0    
   BEGIN     
    INSERT INTO @RequirementSearch (ID,RequirementID)    
    SELECT DISTINCT @Cnt,RM.RequirementID    
    FROM RequirementMaster RM WITH (NOLOCK)    
    INNER JOIN ClientMaster CM WITH (NOLOCK)    
     ON CM.ClientID = RM.ClientID    
    INNER JOIN RequirementStatusTxn RST WITH (NOLOCK)    
     ON RST.RequirementID = RM.RequirementID    
    WHERE CM.ClientID = @SPClientID    
        AND RM.CompanyID=14
   END;    
  IF(@CandidateID>0)    
   BEGIN    
    DELETE FROM @RequirementSearch WHERE RequirementID IN(SELECT RequirementID FROM Selection WITH(NOLOCK) WHERE CandidateID=@CandidateID)    
    
   END    
--------------------------- END ----------------------    
    
---------------------- RequirementID wise ------------    
  IF @StartDate IS NOT NULL    
   BEGIN    
    SET @StartDate =DATEADD(D, DATEDIFF(d, 0, @StartDate), 0)         
    SET @EndDate = DATEADD(ms, 86399997, @EndDate);    
    SET @Cnt = @Cnt + 1    
    INSERT INTO @RequirementSearch (ID, RequirementID)    
     SELECT @Cnt, RM.RequirementID     
     FROM RequirementMaster RM WITH(NOLOCK)     
     INNER JOIN RequirementDates RD WITH(NOLOCK)     
      ON RD.RequirementID=RM.RequirementID       
     INNER JOIN  @RequirementSearch t1    
      ON t1.RequirementID = rm.RequirementID    
     WHERE RD.CreatedDate BETWEEN @StartDate AND @EndDate and t1.ID=(@cnt-1)    
   END;      
--------------------------- END ----------------------    
    
    
---------------------- Job wise ------------    
  IF @RequirementID>0    
   BEGIN    
    SET @Cnt = @Cnt + 1    
    INSERT INTO @RequirementSearch (ID, RequirementID)    
     SELECT @Cnt, RM.RequirementID     
     FROM RequirementMaster RM WITH(NOLOCK)        
     INNER JOIN  @RequirementSearch t1    
      ON t1.RequirementID = rm.RequirementID    
     WHERE RM.RequirementID=@RequirementID and t1.ID=(@cnt-1)    
   END;      
--------------------------- END ----------------------    
    
    
---------------------- Status Wise Search ------------    
  IF @StatusID>0    
   BEGIN    
    SET @Cnt = @Cnt + 1    
    INSERT INTO @RequirementSearch (ID, RequirementID)    
     SELECT @Cnt, RM.RequirementID     
     FROM RequirementMaster RM WITH(NOLOCK)        
     INNER JOIN RequirementStatusTxn RST WITH(NOLOCK)     
      ON RST.RequirementID = RM.RequirementID    
     INNER JOIN StatusMaster SM WITH(NOLOCK)     
      ON SM.StatusId = RST.StatusID    
     INNER JOIN  @RequirementSearch t1    
      ON t1.RequirementID = rm.RequirementID    
     WHERE SM.StatusID=@StatusID   and t1.ID=(@cnt-1)       
   END;       
--------------------------- END ----------------------    
    
---------------------- Job Contract --------------    
  IF @JobTypeID>0    
   BEGIN    
    SET @Cnt = @Cnt + 1    
    INSERT INTO @RequirementSearch (ID, RequirementID)    
    SELECT @Cnt, RM.RequirementID     
    FROM RequirementMaster RM WITH(NOLOCK)    
    INNER JOIN  @RequirementSearch t1    
     ON t1.RequirementID = rm.RequirementID    
    WHERE RM.JobTypeID=@JobTypeID and t1.ID=(@cnt-1)    
         
   END;      
--------------------------- END ----------------------    
---------------------- Job title Search --------------    
  IF @JobTitle IS NOT NULL    
   BEGIN    
    SET @Cnt = @Cnt + 1    
    INSERT INTO @RequirementSearch (ID, RequirementID)    
    SELECT @Cnt, RM.RequirementID     
    FROM RequirementMaster RM WITH(NOLOCK)    
    INNER JOIN  @RequirementSearch t1    
     ON t1.RequirementID = rm.RequirementID    
    INNER JOIN JobTitleMaster JTM WITH(NOLOCK)    
     ON JTM.JobTitleID=RM.JobTitleID    
    WHERE JTM.JobTitleText IN (SELECT DATA FROM dbo.Udf_SC_Split(@JobTitle, ',')) and t1.ID=(@cnt-1)    
         
   END;      
--------------------------- END ----------------------    
    
    
---------------------- City Wise Search --------------    
  IF @CityNames IS NOT NULL AND @CityNames <> ''    
   BEGIN    
    SET @Cnt = @Cnt + 1    
    INSERT INTO @RequirementSearch (ID, RequirementID)    
    SELECT @Cnt, RM.RequirementID     
    FROM RequirementMaster RM WITH(NOLOCK)    
     INNER JOIN RequirementLocation RL WITH(NOLOCK)    
      ON RM.RequirementID = RL.RequirementID    
     INNER JOIN AddressMASter AM WITH(NOLOCK)    
      ON RL.AddressID = AM.AddressID    
     INNER JOIN ZIPCodeMASter ZCM WITH(NOLOCK)    
      ON AM.ZIPCodeID = ZCM.ZIPCodeID    
     INNER JOIN CityMaster CM WITH(NOLOCK)    
      ON CM.CityID = ZCM.CityID     
     INNER JOIN StateMaster SM WITH(NOLOCK)    
      ON SM.StateID = CM.StateID    
     INNER JOIN @RequirementSearch t1    
      ON t1.RequirementID = rm.RequirementID    
     WHERE CM.CityName IN (SELECT Data FROM dbo.Udf_SC_Split(@CityNames,',')) and t1.ID=(@cnt-1)    
         
   END;      
--------------------------- END ----------------------    
    
---------------------- Zipcode Wise Search -----------    
  IF @ZipCode IS NOT NULL AND @ZipCode <> ''    
   BEGIN    
    SET @Cnt = @Cnt + 1    
    INSERT INTO @RequirementSearch (ID, RequirementID)    
     SELECT @Cnt, RM.RequirementID     
     FROM RequirementMaster RM WITH(NOLOCK)    
      INNER JOIN RequirementLocation RL WITH(NOLOCK)    
       ON RM.RequirementID = RL.RequirementID    
      INNER JOIN AddressMASter AM WITH(NOLOCK)    
       ON RL.AddressID = AM.AddressID    
      INNER JOIN ZIPCodeMaster ZCM WITH(NOLOCK)    
       ON AM.ZIPCodeID = ZCM.ZIPCodeID    
      INNER JOIN CityMaster CM WITH(NOLOCK)    
       ON CM.CityID = ZCM.CityID     
      INNER JOIN StateMaster SM WITH(NOLOCK)    
       ON SM.StateID = CM.StateID    
      INNER JOIN  @RequirementSearch t1    
       ON t1.RequirementID = rm.RequirementID    
      WHERE ZCM.ZIPCodeID IN (SELECT Data FROM dbo.Udf_SC_Split(@ZipCode,',')) and t1.ID=(@cnt-1)    
   END       
--------------------------- END ----------------------    
    
    
  ;WITH ReqIDs  AS     
     (    
      SELECT ROW_NUMBER() OVER(PARTITION BY tt.RequirementID ORDER BY tt.RequirementID) RN,     
      tt.RequirementID     
      FROM @RequirementSearch tt where ID=@cnt    
     )     
    INSERT INTO @FinalRequirementSearch(RequirementID, CNT)    
    SELECT ttt.RequirementID,rn    
    FROM ReqIDs ttt     
  WHERE rn = 1     
          
  SELECT RM.RequirementID    
      ,RM.RequirementCode    
   ,JT.JobTitleText    
   ,RD.CreatedDate    
   ,ST.StatusName    
   ,MainAddress=AD.MainAddress    
      ,DM.DepartmentName    
   ,JC.JobCollectionID       
   ,JC.Source    
   ,COUNT(1) OVER () TotalCount    
  FROM @FinalRequirementSearch RS      
   INNER JOIN RequirementMaster RM WITH(NOLOCK)     
    ON RS.RequirementID = RM.RequirementID    
   LEFT JOIN JobTitleMaster JT WITH (NOLOCK)     
    ON RM.JobTitleID = JT.JobTitleID    
   LEFT JOIN JobTypeMaster JTM WITH (NOLOCK)     
    ON RM.JobTypeID = JTM.JobTypeID    
   LEFT JOIN RequirementDates RD WITH (NOLOCK)     
    ON RD.RequirementID = RM.RequirementID    
   LEFT JOIN RequirementStatusTxn RST WITH (NOLOCK)     
    ON RST.RequirementID = RM.RequirementID    
   LEFT JOIN StatusMaster ST WITH (NOLOCK)     
    ON RST.StatusID = ST.StatusID     
   LEFT JOIN DepartmentMaster DM WITH (NOLOCK)     
    ON DM.DepartmentID = RM.DepartmentID    
   LEFT JOIN RequirementLocation RL WITH (NOLOCK)     
    ON RM.RequirementID = RL.RequirementID     
   LEFT JOIN vw_SC_AddressDetail AD WITH (NOLOCK)     
    ON AD.AddressID = RL.AddressID    
   LEFT JOIN JobPostTxn JPT WITH(NOLOCK)    
    ON JPT.RequirementID=RM.RequirementID     
     AND JPT.TalentChannelID=3 --SourceAbled Channel    
   LEFT JOIN JobCollection JC WITH (NOLOCK)     
    ON JC.JobcollectionID=JPT.JobcollectionID       
   ORDER BY RM.RequirementID DESC    
        OPTION(RECOMPILE);     
   SET NOCOUNT OFF;    
 END TRY    
 BEGIN CATCH    
  EXEC uspErrorHandling;    
    END CATCH;    
END

GO

