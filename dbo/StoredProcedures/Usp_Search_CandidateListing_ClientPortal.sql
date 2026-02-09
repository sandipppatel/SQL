    
CREATE PROCEDURE [Usp_Search_CandidateListing_ClientPortal]    
/*      
Author  : Sandip patel      
Updated On : 11/03/2025      
Description : Advance Search for Candidate details...............      
Parameters :       
Exec [dbo].[Usp_Search_CandidateListing_ClientPortal]      
     @PageNo = 1,      
     @PageSize = 50,      
     @SearchString = '""',      
     @ZipCode = '',      
     @Miles  = 0,      
     @ResumePostedStart = null,      
     @ResumePostedEnd =NULL,      
     @IsHotList = 0,      
     @IsRecentlySub = 0,      
     @IsRAR     = 0               
     ,@OrderBy   = 'CandidateID'            
     ,@SortBy    = 1      
     ,@StateIDs  = ''               
     ,@CandidateFlagStatus = 0      
     ,@CompanyID         =1      
     ,@IsParentCompany    = 0      
     ,@CountryID          =1      
     ,@StateID            =0      
     ,@CityID             =0      
     ,@UserID             =9397      
     ,@ExcludeSATeam      =NULL      
     ,@HasResume          =-1      
	 ,@ClientID   = 227  
     ,@CandidateTypeId    =0      
      
*********************************************************************************      
** Change History      
*********************************************************************************      
** CR   Date         Author    Description (Why this change)      
** --   --------    -------    ------------------------------------      
 ******************************************************************************/    
--DECLARE       
@PageNo INT = 1,    
@PageSize INT = 20,    
@SearchString VARCHAR(8000) = '""',    
--@ZipCode CHAR(11) = '27546',    
@ZipCode CHAR(11) =NULL,    
@Miles INT = null,    
@ResumePostedStart DATETIME = NULL, ------'01/01/2023',      
@ResumePostedEnd DATETIME = NULL,  -----'03/31/2023',      
@IsHotList BIT = 0,    
@IsRecentlySub BIT = 0,    
@IsRAR BIT = 0,    
@OrderBy VARCHAR(50) = 'CreatedDate',    
@SortBy VARCHAR(5) = 'DESC',    
@StateIDs VARCHAR(50) = '',    
@CandidateFlagStatus INT = 0,    
@CompanyID INT = 1,    
@IsParentCompany BIT = 0,    
@CountryID INT = 0,    
@StateID INT = 0,    
@CityID INT = 0,    
@UserID INT = 12349,    
@ExcludeSATeam INT = 0,    
@HasResume INT = -1,    
@CandidateTypeId INT = 0,    
@CandidateSourceMasterID INT = 0,    
@CandidateSourceTxnID INT = 0,    
@ClientID INT = 227,    
@JobCoachID INT = 0,    
@LoginTypeID INT = 0,    
@JobSearchPriorityID INT = 0,     -- Added by Subathra On May 24 2023 for JobSearchStatus wise filter      
@ProviderID INT = 0    
AS    
BEGIN    
 BEGIN TRY    
    
  ---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;    
  SET NOCOUNT ON;    
    
  IF @SearchString IS NULL    
   OR @SearchString = ''    
  BEGIN    
   SET @SearchString = '""';    
  END;    
  ELSE    
  BEGIN    
   SET @SearchString = dbo.udf_ProperStringforFullTextSearch(@SearchString);    
  END;    
  DECLARE @RID INT = 0,@CompID INT = 0;    
    
  DECLARE @FirstRec INT    
  SELECT @FirstRec = (@PageNo - 1) * @PageSize;    
    
  DECLARE @DayRange INT=90        
  IF @ResumePostedStart ='' OR @ResumePostedStart IS NULL        
    BEGIN        
    SELECT @DayRange=Cast(KeyValue as int ) FROM AppConfig WITH(NOLOCK) WHERe CompanyID=@CompanyID AND KeyText='CandidateDetails.DateFilter.DateRange'        
    SET @ResumePostedStart=DateAdd(day,-@DayRange,GETDATE())        
    SET @ResumePostedEnd=GETDATE()       
        
    END        
           
    SET @ResumePostedStart = @ResumePostedStart + '00:00:00.000'             
    SET @ResumePostedEnd = @ResumePostedEnd + '23:59:59.999'          
        
          
     
     
  Print '-----------------Start Search -------------'    
  --------------------------Start Search ------------------------------------      
  IF OBJECT_ID('tempdb..#CandidateList') IS NOT NULL        
    BEGIN        
     DROP TABLE #CandidateList      
    END        
   IF OBJECT_ID('tempdb..#CandidateSlist') IS NOT NULL        
    BEGIN        
     DROP TABLE #CandidateSlist        
    END              
   CREATE TABLE #CandidateList(CandidateID INT PRIMARY KEY)        
   CREATE TABLE #CandidateSlist (ID INT, CandidateID INT)        
        
  DECLARE @cnt INT = 1    
    
  ---DECLARE @CndIDs TABLE (CandidateID INT ,ID INT);    
    
  INSERT INTO #CandidateList(CandidateID)    
   SELECT DISTINCT    
     CM.CandidateID    
    FROM CandidateMaster CM WITH (NOLOCK)    
  WHERE (cm.ClientID = @ClientID)    
     AND CAST(ProfileUpdatedOn as DATE)  BETWEEN  CAST(@ResumePostedStart as DATE) and CAST(@ResumePostedEnd as DATE)    
     AND ((@CountryID > 0 and CM.CountryID = @CountryID) OR (@CountryID = 0 and 1=1))    
    
     AND cm.CompanyID = @CompanyID  
     
   AND NOT EXISTS (SELECT    
     1    
    FROM vw_Hired hc WITH (NOLOCK)    
    WHERE hc.CandidateID = CM.CandidateID   
	AND HC.ActionTaken = 7 
    AND EmploymentProjectStatusMasterID IN (1, 9, 11) -- todo: commented AND HC.Actionid=7--ActionTaken=7      
   )    
    
   AND NOT EXISTS (
    SELECT    
     CandidateID    
    FROM vw_DirectHiredOrConvertToPermCandidateList a WITH (NOLOCK)    
    WHERE a.CandidateID = CM.CandidateID    
   )    
 
 
     
    
    
      
  Insert into #CandidateSlist (CandidateID, ID)    
  Select CandidateID, @cnt FROM #CandidateList WITH(NOLOCK)    
    
  --Select CandidateID, @cnt FROM #CandidateList WITH(NOLOCK)    
    
  -- SELECT *, @cnt from @CndIDs      
      
  --Print '----------------- Zipcode wise Search -------------'    
  --------------- Zipcode wise Search ---------------------------------------      
  IF @ZipCode <> '0'    
   AND @ZipCode <> ''    
   AND @ZipCode IS NOT NULL    
  BEGIN    
   DECLARE @HighLatitude FLOAT;    
   DECLARE @LowLatitude FLOAT;    
   DECLARE @HighLongitude FLOAT;    
   DECLARE @LowLongitude FLOAT;    
   DECLARE @StartLatitude FLOAT;    
   DECLARE @StartLongitude FLOAT;    
   DECLARE @LatitudeRange FLOAT;    
   DECLARE @LongitudeRange FLOAT;    
   --PRINT @Zipcode      
   IF @Miles = ''    
    OR @Miles IS NULL    
    OR @Miles = 0 -----  Add Condition for @Mile is Zero then handle minimum Miles = 5      
   BEGIN    
    SET @Miles = 5;    
   END    
    
   SELECT    
    @StartLatitude = Latitude    
      ,@StartLongitude = Longitude    
   --FROM Zipcodemaster WITH (NOLOCK)      
   FROM vw_AddressDetail WITH (NOLOCK)    
   WHERE ZipCode = @ZipCode    
   AND CountryID = @CountryID;    
    
   SET @LongitudeRange = @Miles / (((COS(@StartLatitude * PI() / 180) * 6076.0) / 5280.0) * 60);    
   SET @LatitudeRange = @Miles / 69.045454545454545454545454545455;    
   SET @HighLatitude = @StartLatitude + SQRT(@Miles * @Miles / 4766.8999155991);    
   SET @LowLatitude = 2 * @StartLatitude - @HighLatitude;    
   SET @HighLongitude = @StartLongitude + SQRT(@Miles * @Miles / (4784.39411916406 * COS(2 * @StartLatitude / 114.591559026165) * COS(2 * @StartLatitude / 114.591559026165)));    
   SET @LowLongitude = 2 * @StartLongitude - @HighLongitude;    
    
   --SElect 'Zipcode wise search', @LowLongitude, @HighLongitude, @LowLatitude, @HighLatitude      
   SET @cnt = @cnt + 1    
   INSERT INTO #CandidateSlist (CandidateID, ID)    
    SELECT DISTINCT    
     CandidateID    
       ,@cnt    
    FROM vw_CandidateBasicDetail CM WITH (NOLOCK)    
    WHERE CM.Longitude BETWEEN @LowLongitude AND @HighLongitude    
    AND CM.Latitude BETWEEN @LowLatitude AND @HighLatitude    
    AND EXISTS (SELECT    
      1    
     FROM #CandidateList C    
     WHERE C.CandidateID = CM.CandidateID)    
  END;    
    
       
    
  ---------------------- City Wise Search --------------------------      
    
  IF (@CityID > 0    
   AND @CityID IS NOT NULL)    
  BEGIN    
   SET @cnt = @cnt + 1    
   INSERT INTO #CandidateSlist (CandidateID, ID)    
    SELECT DISTINCT    
     CM.CandidateID    
       ,@cnt    
    FROM vw_CandidateBasicDetail CM WITH (NOLOCK)    
    WHERE CM.CityID = @CityID    
    AND EXISTS (SELECT    
      1    
     FROM #CandidateList C    
     WHERE C.CandidateID = CM.CandidateID)    
   --SELECT 'City wise search'      
  END;    
 
     
    
  -------------------- State Wise Search --------------------------      
  IF (@StateID > 0    
   AND @StateID IS NOT NULL)    
  BEGIN    
   SET @cnt = @cnt + 1    
   INSERT INTO #CandidateSlist (CandidateID, ID)    
    SELECT DISTINCT    
     CM.CandidateID    
       ,@cnt    
    FROM vw_CandidateBasicDetail CM WITH (NOLOCK)    
    WHERE CM.StateID = @StateID    
    AND EXISTS (SELECT    
      1    
     FROM #CandidateList C    
     WHERE C.CandidateID = CM.CandidateID)    
   --SELECT 'State wise search'      
  END;    
   
  -------------------- SearchString Wise Search --------------------------      
  IF (@SearchString IS NOT NULL     
   AND @SearchString != '""')    
  BEGIN    
  --Select 'Search with Values'    
   SET @cnt = @cnt + 1    
   INSERT INTO #CandidateSlist (CandidateID, ID)    
    SELECT DISTINCT    
     CandidateID    
       ,@cnt    
    FROM ( -- Table name is 'X'      
     SELECT    
      CR.CandidateID    
     FROM CandidateResume CR WITH (NOLOCK)    
     WHERE CONTAINS(CR.ResumeContent, @SearchString)    
     AND EXISTS (SELECT    
       1    
      FROM #CandidateList C    
      WHERE C.CandidateID = CR.CandidateID)    
		UNION    
		 SELECT    
		  CMM.CandidateID    
		 FROM vw_CandidateBasicSearch CMM WITH (NOLOCK)    
		 WHERE CONTAINS((CMM.CandidateName,    
		 CMM.Email,    
		 CMM.Mobile,    
		 CMM.Work,    
		 CMM.Fax    
		), @SearchString)    
			 AND EXISTS (SELECT    
			   1    
			  FROM #CandidateList C    
			  WHERE C.CandidateID = CMM.CandidateID)    
		 UNION    
		 SELECT    
		  CAE.CandidateID    
		 FROM CandidateAdditionalEmail CAE WITH (NOLOCK)    
		 WHERE CONTAINS(AdditionalEmail, @SearchString)    
		 AND EXISTS (SELECT    
		   1    
		  FROM #CandidateList C    
		  WHERE C.CandidateID = CAE.CandidateID)    
     --UNION    
     --SELECT    
     -- CR.CandidateID    
     --FROM SkillMaster SM WITH (NOLOCK)    
     --CROSS APPLY (SELECT    
     --  SkillID    
     --    ,SkillsID    
     -- FROM SkillDetail WITH (NOLOCK)    
     -- WHERE SkillID = SM.SkillID) sd    
     --CROSS APPLY (SELECT    
     --  SkillsID    
     --    ,ResumeID    
     -- FROM ResumeSkills WITH (NOLOCK)    
     -- WHERE SkillsID = sd.SkillsID) RS    
     --CROSS APPLY (SELECT    
     --  CandidateID    
     -- FROM CandidateResume WITH (NOLOCK)    
     -- WHERE ResumeID = RS.ResumeID) CR    
     --WHERE CONTAINS(SM.SkillName, @SearchString)    
     --AND EXISTS (SELECT    
     --  1    
     -- FROM #CandidateList C    
     -- WHERE C.CandidateID = CR.CandidateID)    
     --UNION    
     --SELECT    
     -- CTX.CandidateID    
     --FROM CandidateTypeMaster CTT WITH (NOLOCK)    
     --INNER JOIN CandidateTypeTxn CTX WITH (NOLOCK)    
     -- ON CTT.CandidateTypeId = CTX.CandidateTypeId    
     --WHERE   CONTAINS(CTT.CandidateTypeText, @SearchString) AND    
     -- EXISTS (SELECT    
     --  1    
     -- FROM #CandidateList C    
     -- WHERE C.CandidateID = CTX.CandidateID)    
     --GROUP BY CTX.CandidateID    
     --UNION    
     --SELECT    
     -- cn.CandidateID    
     --FROM CandidateNotes cn WITH (NOLOCK)    
     --WHERE CONTAINS(Notes, @SearchString) AND    
     -- EXISTS (SELECT    
     --  1    
     -- FROM #CandidateList C    
     -- WHERE C.CandidateID = cn.CandidateID)    
     ) X    
  END;    
     
     
     
  ---------------------------------------------------------------------------------------       
  IF OBJECT_ID('TEMPDB..#FinalCandidateList') IS NOT NULL    
  BEGIN    
   DROP TABLE #FinalCandidateList;    
  END    
  CREATE TABLE #FinalCandidateList (    
   CandidateID INT    
     ,TotalCNT INT    
     ,SR INT IDENTITY (1, 1)    
  )    

  -----------------------------------------------------------------------------------------  
  ;    
  WITH CandidateIDs    
  AS    
  (SELECT    
    ROW_NUMBER() OVER (PARTITION BY tt.CandidateID ORDER BY tt.CandidateID) RN    
      ,tt.CandidateID    
   FROM #CandidateSlist tt)    
  INSERT INTO #FinalCandidateList (CandidateID, TotalCNT)    
   SELECT    
    ttt.CandidateID    
      ,COUNT(1) OVER ()    
   FROM CandidateIDs ttt    
   INNER JOIN CandidateMaster CM WITH (NOLOCK)    
    ON CM.CandidateID = ttt.CandidateID    
   LEFT JOIN vw_ReferredCandidates rc WITH (NOLOCK)    
    ON rc.CandidateID = CM.CandidateID    
   WHERE RN = @cnt    
   ORDER BY CASE    
    WHEN @OrderBy = 'Email' AND    
     @SortBy = 'ASC' THEN CM.Email    
   END ASC,    
   CASE    
    WHEN @OrderBy = 'Email' AND    
     @SortBy = 'DESC' THEN CM.Email    
   END DESC,    
   CASE    
    WHEN @OrderBy = 'FirstName' AND    
     @SortBy = 'ASC' THEN CM.FirstName    
   END ASC,    
   CASE    
    WHEN @OrderBy = 'FirstName' AND    
     @SortBy = 'DESC' THEN CM.FirstName    
   END DESC,    
   CASE    
    WHEN @OrderBy = 'CandidateID' AND    
     @SortBy = 'ASC' THEN CM.CandidateID    
   END DESC,    
   CASE    
    WHEN @OrderBy = 'CandidateID' AND    
     @SortBy = 'DESC' THEN CM.CandidateID    
   END DESC,    
   CASE    
    WHEN @OrderBy = 'CreatedDate' AND    
     @SortBy = 'ASC' THEN CM.ProfileUpdatedOn    
   END ASC,    
   CASE    
    WHEN @OrderBy = 'CreatedDate' AND    
     @SortBy = 'DESC' THEN CM.ProfileUpdatedOn    
   END DESC    
   OFFSET @FirstRec ROWS     FETCH NEXT @PageSize ROWS ONLY    
   OPTION (RECOMPILE);      
    
      
    
    
    
      
  SELECT    
   CM.CandidateID    
     ,CM.CompanyID    
     ,ISNULL(NULLIF(CONCAT(CM.FirstName, ' ', NULLIF(CONCAT(CM.LastName, ' '), ' ')), ''), CM.Email) AS CandidateName    
     ,(SELECT    
     dbo.udf_GetCandidateNameForMasking(CM.CandidateID, @UserID, 0))    
   AS CandidateNm    
     ,CM.CandidateAddress AS CandidateAddress    
     ,CM.Email    
     ,CASE    
    WHEN IsGAC.IsGetAccessOfCandidateByUserID = 1 THEN REPLACE(CM.Home, '-', '')    
    ELSE STUFF(REPLACE(CM.Home, '-', ''), 1, 6, 'XXX-XXX-')    
   END AS Home    
     ,CASE    
    WHEN IsGAC.IsGetAccessOfCandidateByUserID = 1 THEN REPLACE(CM.Mobile, '-', '')    
    ELSE STUFF(REPLACE(CM.Mobile, '-', ''), 1, 6, 'XXX-XXX-')    
   END AS Mobile    
     ,CASE    
    WHEN IsGAC.IsGetAccessOfCandidateByUserID = 1 THEN REPLACE(CM.Fax, '-', '')    
    ELSE NULL    
   END AS Fax    
     ,CASE    
    WHEN IsGAC.IsGetAccessOfCandidateByUserID = 1 THEN REPLACE(CM.Work, '-', '')    
    ELSE STUFF(REPLACE(CM.Work, '-', ''), 1, 6, 'XXX-XXX-')    
   END AS Work    
     ,CASE    
    WHEN IsGAC.IsGetAccessOfCandidateByUserID = 1 THEN CM.WorkExt    
    ELSE NULL    
   END AS WorkExt    
     ,CASE    
    WHEN IsGAC.IsGetAccessOfCandidateByUserID = 1 THEN 1    
    ELSE 0    
   END AS HasMobileAccessIFSSIOH    
     ,CASE    
    WHEN EXISTS (SELECT    
       CandidateID    
      FROM vw_CandidateCurrentStageIfSSIOH a WITH (NOLOCK)    
      WHERE a.CandidateID = CM.CandidateID) AND    
     (SELECT    
       RoleID    
      FROM UserMaster WITH (NOLOCK)    
      WHERE UserID = @UserID)    
     IN (4, 5) AND    
     (SELECT    
       CompanyID    
      FROM UserMaster WITH (NOLOCK)    
      WHERE UserID = @UserID)    
     = 1 AND    
     (NOT EXISTS (SELECT    
       IsApproved    
      FROM SendRequestForCandidate WITH (NOLOCK)    
      WHERE RequestSentBy = @UserID    
      AND CandidateID = CM.CandidateID    
      AND ActionTakenBy IS NOT NULL)    
     ) THEN (SELECT    
       UserID    
      FROM UserMaster WITH (NOLOCK)    
      WHERE UserID = (SELECT TOP 1    
        UserID    
       FROM MultipleSelection MS WITH (NOLOCK)    
       JOIN SingleSelection SS WITH (NOLOCK)    
        ON MS.SelectionID = SS.SelectionID    
       JOIN Selection S WITH (NOLOCK)    
        ON S.SelectionID = SS.SelectionID    
        AND S.CandidateID = CM.CandidateID    
       WHERE MS.ActionTaken IN (3, 4, 5, 6, 7)    
       ORDER BY MS.ActionTaken DESC))    
    ELSE 0    
   END AS LastAccessIFSSIOH    
     ,canM.CreatedDate    
	 ,canM.ProfileUpdatedOn
      
     ,CSK.CandidateSkills    
     ,SubmissionHistory = (SELECT  Top 1 S.SelectionID     
   FROM Selection S WITH (NOLOCK)    
   INNER JOIN MultipleSelection MS WITH (NOLOCK)    
    ON S.SelectionID = MS.SelectionID    
   WHERE MS.ActionTaken >= 3    
   and S.CandidateID = canM.CandidateID)    
     ,IsHotListed =    
   CASE    
    WHEN FLAGS.hotlisted >= 1 THEN 1    
    ELSE 0    
   END    
     ,IsDNC =    
   CASE    
    WHEN FLAGS.DNC >= 1 THEN 1    
    ELSE 0    
   END    
     ,CandidateFlagStatus =    
   CASE    
    WHEN FLAGS.UnSubscribe >= 1 THEN 1    
    ELSE 0    
   END    
     ,IsNotHireable =    
   CASE    
    WHEN FLAGS.Nothireable >= 1 THEN 1    
    ELSE 0    
   END    
     ,InActive =    
   CASE    
    WHEN FLAGS.InActive >= 1 THEN 1    
    ELSE 0    
   END    
     ,CM.VerifiedByEmail    
     , --------------• For Task:   Task 1462:Highlight Invalid Emails      
   PreferredCity =    
   STUFF((SELECT    
     ', ' + RCityM.CityName    
    FROM CandidateRelocation CRL WITH (NOLOCK)    
    INNER JOIN CityMaster RCityM WITH (NOLOCK)    
     ON RCityM.CityID = CRL.CityID    
    WHERE CRL.CandidateID = CM.CandidateID    
    FOR XML PATH (''))    
   , 1, 2, '')    
     ,PreferredState =    
   STUFF((SELECT    
     ', ' + RSM.StateName    
    FROM CandidateRelocation CRL WITH (NOLOCK)    
    INNER JOIN StateMaster RSM WITH (NOLOCK)    
     ON RSM.StateID = CRL.StateID    
    WHERE CRL.CandidateID = CM.CandidateID    
    FOR XML PATH (''))    
   , 1, 2, '')    
     ,    
   --Company.CompanyName,      
   CompanyName =    
   CASE    
    WHEN canM.CompanyID = -1 AND    
     canM.ClientID = -1 THEN canM.OtherCandidateSource    
    WHEN canM.CompanyID = -1 AND    
     canM.ClientID = 0 THEN canM.OtherCandidateSource    
    WHEN canM.CandidateSourceTxnID = 7 THEN canM.OtherCandidateSource    
    --WHEN canM.CandidateSourceMasterID = 12 THEN 'Website application'      
    WHEN canM.CandidateSourceTxnID = 9 AND    
     canM.AssignedJobCoach <> 0 THEN (SELECT    
       DisplayUserName    
      FROM UserMaster WITH (NOLOCK)    
      WHERE UserID = canM.AssignedJobCoach)    
    WHEN canM.ClientID > 0 AND    
     canM.CandidateSourceTxnID = 6 THEN client.ClientName    
    WHEN canM.CompanyID > 0 AND    
     canM.CandidateSourceTxnID IN (3, 4) THEN Company.CompanyName    
    ELSE ''    
   END    
     ,(SELECT    
     ISNULL(    
     STUFF((SELECT    
       ',' + CandidateTypeText    
      FROM CandidateTypeMaster CTT WITH (NOLOCK)    
      INNER JOIN CandidateTypeTxn CTX WITH (NOLOCK)    
       ON CTT.CandidateTypeId = CTX.CandidateTypeId    
      WHERE CTX.CandidateID = CM.CandidateID    
      GROUP BY CandidateTypeText    
      ORDER BY CandidateTypeText    
      FOR XML PATH (''))    
     , 1, 1, ''), '-'))    
   AS CandidateType    
     ,(SELECT    
     ISNULL((SELECT TOP 1    
       CandidateNotes    
      FROM CandidateTypeTxn WITH (NOLOCK)    
      WHERE CandidateID = CM.CandidateID)    
     , '-'))    
   AS OtherNotes    
     ,(SELECT    
     ISNULL(    
     STUFF((SELECT    
       ',' + LTRIM(STR(CTT.CandidateTypeId))    
      FROM CandidateTypeMaster CTT WITH (NOLOCK)    
      INNER JOIN CandidateTypeTxn CTX WITH (NOLOCK)    
       ON CTT.CandidateTypeId = CTX.CandidateTypeId    
      WHERE CTX.CandidateID = CM.CandidateID    
      ORDER BY CTT.CandidateTypeId    
      FOR XML PATH (''))    
     , 1, 1, ''), 0))    
   AS CandidateTypeIds    
     ,CASE    
    WHEN EXISTS (SELECT    
       1    
      FROM EmailNotificationToUser ENU WITH (NOLOCK)    
      WHERE CandidateID = CM.CandidateID    
      AND EmailTo IS NOT NULL    
      AND EmailBody IS NOT NULL    
      AND EmailSubject IS NOT NULL    
      AND EmailSentTypeID IS NOT NULL    
      AND CandidateID IS NOT NULL    
      AND CAST(SentDate AS DATE) = CAST(GETDATE() AS DATE)) THEN 1    
    ELSE 0    
   END AS IfSendVerification    
     ,RCreate = (SELECT TOP 1    
	 CONVERT(varchar(11), CreatedDate   ,102) as CreatedDate
    FROM CandidateResume WITH (NOLOCK)    
    WHERE CandidateID = CM.CandidateID    
    ORDER BY CreatedDate DESC)    
     ,TotalCNT AS TotalCount    
     ,AM.Address1 AS Street    
     ,CM.CityID    
     ,CM.StateID    
     ,CM.CityName    
     ,CM.StateName    
     ,(SELECT    
     ISNULL(    
     STUFF((SELECT    
       ', ' +    
       CASE    
        WHEN U.UserID = 1 THEN 'Website application'    
        ELSE DisplayUserName    
       END    
      FROM UserMaster U WITH (NOLOCK)    
      WHERE U.UserID IN (SELECT    
        UserID    
       FROM CandidateAssignTxn WITH (NOLOCK)    
       WHERE CandidateID = CM.CandidateID    
       UNION    
       SELECT    
        AssignedJobCoach    
       FROM CandidateMaster WITH (NOLOCK)    
       WHERE CandidateID = CM.CandidateID)    
      AND U.RoleID IN (3, 4, 5, 18, 19, 20)    
      ORDER BY UserID    
      FOR XML PATH (''))    
     , 1, 1, ''), '-'))    
   AS JobCoaches    
     ,ISNULL((SELECT    
     CASE    
      WHEN U.UserID = 1 THEN 'Website application'    
      ELSE DisplayUserName    
     END    
    FROM UserMaster U WITH (NOLOCK)    
    WHERE U.UserID IN (SELECT    
      PrimaryPOCUserID    
     FROM CandidatePrimaryPOCTxn WITH (NOLOCK)    
     WHERE CandidateID = CM.CandidateID))    
   , '-'    
   ) AS RangamPOC    
     ,HasResume = (    
   CASE    
    WHEN EXISTS (SELECT    
       1    
      FROM vw_CandidateWithResume VCR WITH (NOLOCK)    
      WHERE VCR.CandidateID = CM.CandidateID) THEN 1    
    ELSE 0    
   END)    
     ,canM.CandidateCode    
     ,canM.CandidateSourceMasterID    
     ,canM.OtherCandidateSource    
     ,(SELECT TOP 1    
     SourceText    
    FROM CandidateSourceMaster WITH (NOLOCK)    
    WHERE CandidateSourceMasterID = canM.CandidateSourceMasterID)    
   AS SourceText    
     ,(SELECT TOP 1    
     SourceText    
    FROM CandidateSourceTxn WITH (NOLOCK)    
    WHERE CandidateSourceTxnID = canM.CandidateSourceTxnID)    
   AS SecondarySourceText    
     ,canM.OtherClientJobRestrictTime    
     ,ReferredEmployeeName = (SELECT TOP 1    
     CASE    
      WHEN RT.EmployeeFirstname IS NOT NULL THEN RT.EmployeeFirstname + ' ' + RT.EmployeeLastname    
      ELSE NULL    
     END    
    FROM ReferralTalent RT WITH (NOLOCK)    
    WHERE RT.TalentEmail = CM.Email)    
     ,(SELECT TOP 1    
     CLTT.LoginTypeID    
    FROM CandidateLoginTypeTxn CLTT WITH (NOLOCK)    
    WHERE CLTT.CandidateID = canM.CandidateID    
    AND CLTT.IsActive = 1    
    ORDER BY CLTT.CandidateLoginTypeTxnID DESC)    
   AS LoginTypeID    
     ,(SELECT TOP 1    
     LTM.LoginTypeText    
    FROM LoginTypeMaster LTM WITH (NOLOCK)    
    INNER JOIN CandidateLoginTypeTxn CLTT WITH    
    (NOLOCK)    
     ON CLTT.LoginTypeID = LTM.LoginTypeID    
    WHERE CLTT.CandidateID = canM.CandidateID    
    AND CLTT.IsActive = 1    
    ORDER BY CLTT.CandidateLoginTypeTxnID DESC)    
   AS LoginTypeText    
     ,ShowEngagements = Company.ShowEngagements    
     ,EngProgramName = CompEP.ProgramName    
     ,EngProgramStartDate = CompEP.startdate    
     ,EngagementProgramCohortName = COH.CohortName    
     ,EngagementProgramGroupName = GRP.GroupName    
   ,null JobSearchPriorityID --,CM.JobSearchPriorityID   -- Added by Subathra On May 24 2023      
     ,null JobSearchPriorityText --,CM.JobSearchPriorityText -- Added by Subathra On May 24 2023      
     ,dbo.UDF_CheckCompanyRestriction(1, CM.CandidateID, @UserID, NULL) AS RestrictVisibility    
     ,ProviderName = (SELECT    
     ISNULL(    
     STUFF((SELECT DISTINCT    
       ', ' + CanComM.SupportProviderName    
      FROM SupportProviderCandidateConnection CCM WITH (NOLOCK)    
      LEFT JOIN SupportProviderMaster CanComM WITH (NOLOCK)    
       ON CanComM.SupportProviderID = CCM.SupportProviderID    
      WHERE CCM.CandidateID = CM.CandidateID    
      AND CCM.StatusID = 2    
      AND CCM.IsActive = 1    
      FOR XML PATH (''))    
     , 1, 1, ''), '-'))    
    
  FROM #FinalCandidateList TT WITH (NOLOCK)    
  INNER JOIN vw_CandidateBasicDetail CM WITH (NOLOCK)    
   ON TT.CandidateID = CM.CandidateID    
  INNER JOIN CandidateMaster canM WITH (NOLOCK)    
   ON canM.CandidateID = CM.CandidateID    
  LEFT JOIN CandidateResume CR WITH (NOLOCK)    
   ON CR.CandidateID = CM.CandidateID    
  LEFT JOIN CompanyMaster Company WITH (NOLOCK)    
   ON Company.CompanyID = CM.CompanyID    
  LEFT JOIN ClientMaster client WITH (NOLOCK)    
   ON client.ClientID = canM.ClientID    
  LEFT JOIN dbo.vw_CandidateJobTypes CJT WITH (NOLOCK)    
   ON CJT.CandidateID = CM.CandidateID    
  LEFT JOIN dbo.vw_CandidateSkills CSK WITH (NOLOCK)    
   ON CSK.CandidateID = CM.CandidateID    
  LEFT JOIN CandidateContactTxn CCT WITH (NOLOCK)    
   ON CCT.CandidateID = canM.CandidateID    
  LEFT JOIN AddressMaster AM WITH (NOLOCK)    
   ON CCT.AddressID = AM.AddressID    
  LEFT JOIN (SELECT DISTINCT    
    CandidateID    
      ,SUM(CASE    
     WHEN cfg.Flagid = 5 THEN 1    
     ELSE 0    
    END) hotlisted    
      ,SUM(CASE    
     WHEN cfg.Flagid = 9 THEN 1    
     ELSE 0    
    END) DNC    
      ,SUM(CASE    
     WHEN cfg.Flagid = 8 THEN 1    
     ELSE 0    
    END) UnSubscribe    
      ,SUM(CASE    
     WHEN cfg.Flagid = 10 THEN 1    
     ELSE 0    
    END) Nothireable    
      ,SUM(CASE    
     WHEN cfg.Flagid = 11 THEN 1    
     ELSE 0    
    END) InActive    
   FROM CandidateFlag cfg WITH (NOLOCK)    
   WHERE cfg.FlagID IN (5, 8, 9, 10, 11)    
    AND EXISTS(Select 1 from #FinalCandidateList t WHERE t.CandidateID = cfg.CandidateID)    
   GROUP BY cfg.CandidateID) FLAGS    
   ON FLAGS.CandidateID = CM.CandidateID    
  LEFT JOIN (SELECT    
    TT1.CandidateID    
    ,dbo.UDF_GetAccessOfCandidateByUserID(@UserID, TT1.CandidateID) AS IsGetAccessOfCandidateByUserID    
     FROM #FinalCandidateList AS TT1 WITH (NOLOCK)) AS IsGAC    
   ON IsGAC.CandidateID = CM.CandidateID    
  LEFT JOIN vw_ReferredCandidates rc WITH (NOLOCK)    
   ON rc.CandidateID = CM.CandidateID    
  LEFT JOIN CandidateEngagementProgram CEP WITH (NOLOCK)    
   ON CM.CandidateID = CEP.CandidateID AND Company.ShowEngagements = 1 AND CEP.IsActive = 1    
  LEFT JOIN CompanyEngagementProgram CompEP WITH (NOLOCK)    
   ON CEP.CompanyEngagementProgramID = CompEP.CompanyEngagementProgramID    
    AND CompEP.CompanyID = Company.CompanyID    
  LEFT JOIN EngagementProgramCohort COH WITH (NOLOCK)    
   ON CEP.EngagementProgramCohortID = COH.EngagementProgramCohortID    
  LEFT JOIN EngagementProgramGroup GRP WITH (NOLOCK)    
   ON CEP.EngagementProgramGroupID = GRP.EngagementProgramGroupID    
    
  ORDER BY TT.SR    
       
  SET NOCOUNT OFF;    
 END TRY    
 BEGIN CATCH    
  IF (@@error <> 0)    
   EXEC uspErrorHandling;    
 END CATCH;    
END;

GO

