
        
        
CREATE PROCEDURE[dbo].[Usp_SC_SupportProvider_GetAll_Requirement]         
         
/*         
 Author   : Shilpa Kulkarni          
 Created date : 04 Sept 2024        
 Description  : List Of open requirement to display in TalentArbor Support Provider search requirement         

 */         
@PageNo INT = 1,         
@PageSize INT = 50,         
@Keywords NVARCHAR(500) = '""',         
@CityIDs VARCHAR(200) = NULL,         
@StateIDs VARCHAR(200) = NULL,         
@CountryID INT = 1,         
@ZipCodeIds AS NVARCHAR(500) = NULL,         
@Miles INT = 0,         
@CategoryID VARCHAR(200) = 0,         
@RemoteOptionTypeID VARCHAR(200) = NULL,         
@Employers VARCHAR(MAX) = NULL,         
@CandidateID INT = 0,           
@UserID INT=0,         
@MenuItemID INT=0,         
@SortBy INT = 2,         
@OrderBy VARCHAR(25) = NULL,    
@SupportProviderID INT=0    
AS         
BEGIN         
 BEGIN TRY         
  SET NOCOUNT ON;         
           
  DECLARE @FirstRec INT         
      ,@SCNT INT = 1         
      ,@IsZipCode INT = 0         
      ,@SaveKeyword VARCHAR(500) = ''         
      ,@IsFilter BIT = 0;         
         
  IF @PageNo = 0         
   BEGIN         
    SET @PageNo = 1;         
   END;         
           
  IF @Keywords IS NOT NULL AND @Keywords <> '""'         
   BEGIN             
    SET @Keywords = dbo.Udf_SC_ProperStringforFullTextSearch(@Keywords);         
   END;         
          
  IF @RemoteOptionTypeID=''         
   BEGIN         
    SET @RemoteOptionTypeID=NULL         
   END         
  IF @Employers IS NULL AND  @Employers=''          
   BEGIN         
    SET @Employers=NULL         
   END         
  IF @CategoryID = '0' OR @CategoryID = ''          
   BEGIN         
    SET @CategoryID = NULL;         
   END         
         
  IF @CategoryID = '0' OR @CategoryID = ''          
   BEGIN         
    SET @CategoryID = NULL;         
   END         
         
  SELECT @FirstRec = (@PageNo - 1) * @PageSize;         
           
           
           
  CREATE TABLE #BasicSearchRequirement (RequirementID INT);         
           
  CREATE TABLE #BasicKeywordsRequirement (RequirementID INT);         
  CREATE TABLE #BasicCountryRequirement (RequirementID INT);         
  CREATE TABLE #BasicRemoteRequirement (RequirementID INT);         
  CREATE TABLE #BasicCategoryRequirement (RequirementID INT);         
  CREATE TABLE #BasicEmployerRequirement (RequirementID INT);         
  CREATE TABLE #BasicRadiusRequirement (RequirementID INT);         
         
         
  CREATE TABLE #AssociateClient (ClientID INT);         
         
  DECLARE @IsVMP BIT         
  SELECT @IsVMP=ISNULL(IsVMP,0) FROM SupportProviderMaster WITH(NOLOCK) WHERE SupportProviderID=@SupportProviderID         
         
  IF(@IsVMP=1)         
   BEGIN         
    INSERT INTO #AssociateClient(ClientID)         
    SELECT CRT.ClientID         
    FROM ClientReferralTxn CRT WITH (NOLOCK)          
    INNER JOIN ClientMaster C WITH (NOLOCK)         
     ON C.ClientID = CRT.ClientID           
    INNER JOIN SupportProviderMaster CM WITH (NOLOCK)          
     ON CM.SupportProviderID = CRT.ReferredByCompanyID           
    INNER JOIN ClientReferralStatusTxn CRST WITH (NOLOCK)          
     ON CRST.ClientReferralTxnId = CRT.ClientReferralTxnId                 
    WHERE CM.SupportProviderID = @SupportProviderID         
     AND CM.IsActive=1 --client Status Active         
     AND CRT.IsActive=1 -- associate employer status active         
     AND CRST.AssociatedEmployerStatusMasterID=1 -- associate is approved          
   END         
  ELSE         
   BEGIN         
    INSERT INTO #AssociateClient(ClientID)        
    SELECT ClientID FROM ClientMaster CM WITH(NOLOCK)  WHERE CM.IsActive=1         
   END         
         
         
         
  --==========================================================         
  IF(@MenuItemID=1)--Saved Jobs         
   BEGIN         
    INSERT INTO #BasicSearchRequirement         
    SELECT DISTINCT RM.RequirementID         
    FROM RequirementMaster RM WITH (NOLOCK)         
    INNER JOIN #AssociateClient AC          
     ON AC.ClientID=RM.ClientID         
    INNER JOIN RequirementStatusTxn RST WITH (NOLOCK)         
     ON RST.RequirementID = RM.RequirementID         
    INNER JOIN RequirementUserTxn RUT WITH(NOLOCK)         
     ON RUT.RequirementID=RM.RequirementID         
    WHERE StatusID IN (1,7) -- Open Status/Pipeline         
    AND ISNULL(RequirementCloseTentativeDate,GETDATE())>=GETDATE() --close Date Todat or Greter then Today         
    AND RUT.IsTLApproved=1 -- IS Approved by Accounrt Manager or Tema Lead         
    AND RM.RequirementID IN          
     (SELECT RequirementID FROM UserRequirementActivityTxn WITH(NOLOCK)          
      WHERE JobActivityTypeID=2 AND UserID=@UserID ) --SAVE Job         
   END         
  ELSE IF(@MenuItemID=2) --Applied Jobs         
   BEGIN         
    INSERT INTO #BasicSearchRequirement(RequirementID)         
    SELECT DISTINCT RM.RequirementID         
    FROM RequirementMaster RM WITH (NOLOCK)         
    INNER JOIN #AssociateClient AC          
     ON AC.ClientID=RM.ClientID         
    INNER JOIN RequirementStatusTxn RST WITH (NOLOCK)         
     ON RST.RequirementID = RM.RequirementID         
    --INNER JOIN RequirementUserTxn RUT WITH(NOLOCK)         
    -- ON RUT.RequirementID=RM.RequirementID         
    WHERE StatusID IN (1, 7) -- Open Status/Pipeline         
     --AND ISNULL(RequirementCloseTentativeDate,GETDATE())>=GETDATE() --close Date Todat or Greter then Today         
     --AND RUT.IsTLApproved=1 -- IS Approved by Accounrt Manager or Tema Lead         
     AND RM.RequirementID IN          
      (SELECT RequirementID FROM Selection WITH(NOLOCK)          
       WHERE SelectionID IN(Select SelectionID From CandidateAppliedBySupportProviderTxn WHERE SupportProviderID = @SupportProviderID ) )--Applied Job         
   END         
  ELSE IF(@MenuItemID=3) -- Potential Match | Suchit         
   BEGIN         
    INSERT INTO #BasicSearchRequirement(RequirementID)           
    SELECT DISTINCT RM.RequirementID          
    FROM ResumeMatch RM WITH (NOLOCK)         
     INNER JOIN RequirementMaster RMS WITH (NOLOCK)         
      ON RMS.RequirementID = RM.RequirementID            
     INNER JOIN #AssociateClient AC          
      ON AC.ClientID=RMS.ClientID         
     INNER JOIN RequirementStatusTxn RST WITH (NOLOCK)          
      ON RST.RequirementID = RM.RequirementID               
     INNER JOIN RequirementUserTxn RUT WITH(NOLOCK)         
      ON RUT.RequirementID=RM.RequirementID         
    WHERE StatusID IN (1,7) -- Open Status/Pipeline         
     AND ISNULL(RequirementCloseTentativeDate,GETDATE())>=GETDATE() --close Date Todat or Greter then Today         
     AND RUT.IsTLApproved=1 -- IS Approved by Accounrt Manager or Tema Lead         
     AND CandidateId = @CandidateID              
   END         
  ELSE         
   BEGIN         
    INSERT INTO #BasicSearchRequirement         
    SELECT DISTINCT RM.RequirementID         
    FROM RequirementMaster RM WITH (NOLOCK)         
    INNER JOIN #AssociateClient AC          
     ON AC.ClientID=RM.ClientID         
    INNER JOIN RequirementStatusTxn RST WITH (NOLOCK)         
     ON RST.RequirementID = RM.RequirementID         
    INNER JOIN RequirementUserTxn RUT WITH(NOLOCK)         
     ON RUT.RequirementID=RM.RequirementID         
    WHERE StatusID IN (1,7) -- Open Status/Pipeline         
     AND ISNULL(RequirementCloseTentativeDate,GETDATE())>=GETDATE() --close Date Todat or Greter then Today         
     AND RUT.IsTLApproved=1 -- IS Approved by Accounrt Manager or Tema Lead         
   END         
           
  --==========================================================         
  --By Jobtitle and Keywords         
  --==========================================================         
  IF @Keywords IS NOT NULL AND @Keywords <> '""'         
   BEGIN         
    print 'keywords'           
             
    INSERT INTO #BasicKeywordsRequirement         
    SELECT DISTINCT RM.RequirementID         
    FROM RequirementMaster RM WITH (NOLOCK)         
    INNER JOIN #BasicSearchRequirement tmp          
     ON tmp.RequirementID=RM.RequirementID         
    INNER JOIN JobTitleMASter JT WITH (NOLOCK)         
     ON RM.JobTitleID = JT.JobTitleID         
    WHERE CONTAINS(JT.JobTitleText, @Keywords)         
    UNION         
    SELECT DISTINCT RM.RequirementID         
    FROM RequirementMaster RM WITH (NOLOCK)         
    INNER JOIN #BasicSearchRequirement tmp          
     ON tmp.RequirementID=RM.RequirementID         
    WHERE CONTAINS(RM.RequirementJobDescription, @Keywords)         
         
    SET @SCNT = @SCNT + 1             
   END         
  ELSE         
   BEGIN         
    INSERT INTO #BasicKeywordsRequirement         
    SELECT RequirementID         
     FROM #BasicSearchRequirement tmp               
   END         
         
  --==========================================================         
  --By Location         
  --==========================================================         
  IF (@CountryID IS NOT NULL AND @CountryID > 0)         
   BEGIN         
    print 'country'         
    IF @StateIDs IS NULL AND @CityIDs IS NULL AND @ZipCodeIds IS NULL         
     BEGIN            
       print 'state or city or xipcode'           
      INSERT INTO #BasicCountryRequirement         
      SELECT RM.RequirementID         
      FROM RequirementMaster RM WITH (NOLOCK)         
      INNER JOIN #BasicSearchRequirement tmp          
       ON tmp.RequirementID=RM.RequirementID         
      INNER JOIN RequirementLocation RL WITH (NOLOCK)         
       ON RM.RequirementID = RL.RequirementID         
      INNER JOIN vw_SC_AddressDetail RLOC WITH(NOLOCK)         
       ON RL.AddressID=RLOC.AddressID         
      WHERE RLOC.CountryID=@CountryID         
     END         
    ELSE         
     BEGIN         
      print 'not any of this state or city or xipcode'           
      INSERT INTO #BasicCountryRequirement         
      SELECT RM.RequirementID         
      FROM RequirementMaster RM WITH (NOLOCK)         
      INNER JOIN #BasicSearchRequirement tmp          
       ON tmp.RequirementID=RM.RequirementID         
      INNER JOIN RequirementLocation RL WITH (NOLOCK)         
       ON RM.RequirementID = RL.RequirementID         
      INNER JOIN vw_SC_AddressDetail RLOC WITH(NOLOCK)         
       ON RL.AddressID=RLOC.AddressID         
      INNER JOIN (         
       SELECT ZIPCodeID         
       FROM vw_SC_ZIPCodeMasterDetail ZCM WITH(NOLOCK)         
        WHERE ZCM.CountryID=@CountryID AND ZCM.StateID IN (SELECT DATA FROM dbo.Udf_SC_Split(@StateIDs, ','))         
       UNION          
       SELECT ZIPCodeID         
       FROM vw_SC_ZIPCodeMasterDetail ZCM WITH(NOLOCK)         
        WHERE ZCM.CountryID=@CountryID AND ZCM.CityID IN (SELECT DATA FROM dbo.Udf_SC_Split(@CityIDs, ','))         
       UNION          
       SELECT ZIPCodeID         
       FROM ZIPCodeMaster ZCM WITH(NOLOCK)         
       WHERE ZCM.ZIPcodeID IN (SELECT DATA FROM dbo.Udf_SC_Split(@ZipCodeIds, ','))         
      )x on x.ZIPCodeID=RLOC.ZIPCodeID             
             
     END         
    SET @SCNT = @SCNT + 1;         
   END         
  ELSE         
   BEGIN         
     DECLARE @FilterLocation INT=0         
     IF @StateIDs IS NOT NULL OR  @CityIDs IS NOT NULL OR @ZipCodeIds IS NOT NULL         
      BEGIN         
       SET @FilterLocation=1         
      END         
              
     IF(@FilterLocation=1)         
      BEGIN         
       print 'not any of this state or city or xipcode'           
       INSERT INTO #BasicCountryRequirement         
       SELECT RM.RequirementID         
       FROM RequirementMaster RM WITH (NOLOCK)         
       INNER JOIN #BasicSearchRequirement tmp          
        ON tmp.RequirementID=RM.RequirementID         
       INNER JOIN RequirementLocation RL WITH (NOLOCK)         
        ON RM.RequirementID = RL.RequirementID              INNER JOIN vw_SC_AddressDetail RLOC WITH(NOLOCK)         
        ON RL.AddressID=RLOC.AddressID         
       INNER JOIN (         
        SELECT ZIPCodeID         
        FROM vw_SC_ZIPCodeMasterDetail ZCM WITH(NOLOCK)         
         WHERE ZCM.StateID IN (SELECT DATA FROM dbo.Udf_SC_Split(@StateIDs, ','))         
        UNION          
        SELECT ZIPCodeID         
        FROM vw_SC_ZIPCodeMasterDetail ZCM WITH(NOLOCK)         
         WHERE  ZCM.CityID IN (SELECT DATA FROM dbo.Udf_SC_Split(@CityIDs, ','))         
        UNION          
        SELECT ZIPCodeID         
        FROM ZIPCodeMaster ZCM WITH(NOLOCK)         
        WHERE ZCM.ZIPcodeID IN (SELECT DATA FROM dbo.Udf_SC_Split(@ZipCodeIds, ','))         
       )x on x.ZIPCodeID=RLOC.ZIPCodeID          
       SET @SCNT = @SCNT + 1;         
      END         
     ELSE         
      BEGIN         
       BEGIN         
        INSERT INTO #BasicCountryRequirement         
        SELECT RequirementID         
         FROM #BasicSearchRequirement tmp               
       END         
      END         
               
   END         
           
  --==========================================================         
  --by Employer         
  --==========================================================         
  IF @Employers IS NOT NULL         
   BEGIN         
    print '@Employers type'         
    INSERT INTO #BasicEmployerRequirement         
    SELECT RM.RequirementID         
    FROM RequirementMaster RM WITH (NOLOCK)         
    INNER JOIN #BasicSearchRequirement tmp          
     ON tmp.RequirementID=RM.RequirementID         
    Inner join ClientMaster cat WITH(NOLOCK)         
     ON cat.ClientID=RM.ClientID         
    WHERE ClientName IN (SELECT Data FROM dbo.Udf_SC_Split(@Employers, ','));         
            
    SET @SCNT = @SCNT + 1;         
    SET @IsFilter = 1;         
   END          
  ELSE         
   BEGIN         
    INSERT INTO #BasicEmployerRequirement         
    SELECT RequirementID         
     FROM #BasicSearchRequirement tmp               
   END         
         
  --==========================================================         
  --by Category         
  --==========================================================         
  IF @CategoryID IS NOT NULL         
   BEGIN         
    print 'category type'         
    INSERT INTO #BasicCategoryRequirement         
    SELECT RM.RequirementID         
    FROM RequirementMaster RM WITH (NOLOCK)         
    INNER JOIN #BasicSearchRequirement tmp          
     ON tmp.RequirementID=RM.RequirementID         
    Inner join Categorymaster cat WITH(NOLOCK)         
     ON cat.CategoryID=RM.CategoryID         
    WHERE CategoryNAme IN (SELECT Data FROM dbo.Udf_SC_Split(@CategoryID, ','));         
            
    SET @SCNT = @SCNT + 1;         
    SET @IsFilter = 1;         
   END          
  ELSE         
   BEGIN         
    INSERT INTO #BasicCategoryRequirement         
    SELECT RequirementID         
     FROM #BasicSearchRequirement tmp               
   END         
  --==========================================================         
  --by remote option         
  --==========================================================         
  IF @RemoteOptionTypeID IS NOT NULL         
   BEGIN         
            
    SET @SCNT = @SCNT + 1;         
    print 'remote type'         
    INSERT INTO #BasicRemoteRequirement         
    SELECT RM.RequirementID         
    FROM RequirementMaster RM WITH (NOLOCK)         
    INNER JOIN #BasicSearchRequirement tmp          
     ON tmp.RequirementID=RM.RequirementID         
    LEFT JOIN RemoteOptionTypeMaster ROTM WITH(NOLOCK)         
     ON ROTM.RemoteOptionTypeID=RM.RemoteOptionTypeID         
    WHERE ISNULL(ROTM.DisplayCaption,'Others') IN (SELECT Data FROM dbo.Udf_SC_Split(@RemoteOptionTypeID, ','))                
   END          
  ELSE         
   INSERT INTO #BasicRemoteRequirement         
    SELECT RequirementID         
     FROM #BasicSearchRequirement tmp          
              
           
  --===========================================================         
  --Zipcode Radius         
  --===========================================================         
  DECLARE @CntCity INT=0;           
  SELECT @CntCity =Count(0) FROM dbo.Udf_SC_Split(@CityIDs, ',')         
  IF(@CntCity=-1)         
   BEGIN         
    DECLARE @HighLatitude FLOAT;         
    DECLARE @LowLatitude FLOAT;         
    DECLARE @HighLongitude FLOAT;         
    DECLARE @LowLongitude FLOAT;         
    DECLARE @StartLatitude FLOAT;         
    DECLARE @StartLongitude FLOAT;         
    DECLARE @LatitudeRange FLOAT;         
    DECLARE @LongitudeRange FLOAT;         
             
    DECLARE @CityID INT=0         
    SELECT @CityID =Data FROM dbo.Udf_SC_Split(@CityIDs, ',')         
             
    DECLARE @ZipCodeID INT=0         
    SELECT @ZipCodeID =MIN(ZipCodeID) FROM Zipcodemaster WITH (NOLOCK)         
    WHERE CityID = @CityID;         
         
    SELECT         
     @StartLatitude = Latitude,         
     @StartLongitude = Longitude              
    FROM Zipcodemaster WITH (NOLOCK)         
    WHERE ZIPCodeID= @ZipCodeID;         
           
    SET @LongitudeRange = @Miles / (((COS(@StartLatitude * PI() / 180) * 6076.0) / 5280.0) * 60);         
    SET @LatitudeRange = @Miles / 69.045454545454545454545454545455;         
    SET @HighLatitude = @StartLatitude + SQRT(@Miles * @Miles / 4766.8999155991);         
    SET @LowLatitude = 2 * @StartLatitude - @HighLatitude;         
    SET @HighLongitude = @StartLongitude + SQRT(@Miles * @Miles / (4784.39411916406 * COS(2 * @StartLatitude / 114.591559026165) * COS(2 * @StartLatitude / 114.591559026165)));         
    SET @LowLongitude = 2 * @StartLongitude - @HighLongitude;         
         
    IF @Miles IS NOT NULL AND @Miles <> 0          
     BEGIN          
      DELETE FROM #BasicCountryRequirement         
         
      INSERT INTO #BasicCountryRequirement         
      SELECT RequirementID         
      FROM #BasicSearchRequirement tmp           
               
      INSERT INTO #BasicRadiusRequirement(RequirementID)         
      SELECT RM.RequirementID          
       FROM RequirementMaster RM WITH (NOLOCK)             
       INNER JOIN #BasicSearchRequirement tmp          
        ON tmp.RequirementID=RM.RequirementID         
       INNER JOIN RequirementLocation RL WITH (NOLOCK)         
        ON RM.RequirementID = RL.RequirementID         
       INNER JOIN AddressMASter AM WITH (NOLOCK)         
        ON RL.AddressID = AM.AddressID         
       INNER JOIN ZIPCodeMASter ZCM WITH (NOLOCK)         
        ON AM.ZIPCodeID = ZCM.ZIPCodeID         
       INNER JOIN CityMaster CM WITH (NOLOCK)         
        ON CM.CityID = ZCM.CityID         
       INNER JOIN StateMaster SM WITH (NOLOCK)         
        ON SM.StateID = CM.StateID         
       WHERE (ZCM.Longitude BETWEEN @LowLongitude AND @HighLongitude         
       AND ZCM.Latitude BETWEEN @LowLatitude AND @HighLatitude)         
     END;         
    ELSE         
     BEGIN         
      INSERT INTO #BasicRadiusRequirement         
      SELECT RequirementID         
      FROM #BasicSearchRequirement tmp           
     END         
   END         
  ELSE         
   BEGIN         
    INSERT INTO #BasicRadiusRequirement         
    SELECT RequirementID         
    FROM #BasicSearchRequirement tmp           
   END         
         
         
  SELECT         
   RM.RequirementID         
     ,RM.RequirementCode         
     ,CAST(ISNULL(RM.IsNationwide, 0) AS BIT) AS IsNationwide         
     ,ISNULL(RM.RemoteOptionTypeID, 0) AS RemoteOptionTypeID         
   --  ,RemoteOptionTypeName=(CASE         
   -- WHEN ROTM.DisplayText = 'Yes' THEN 'Remote'         
   -- WHEN ROTM.DisplayText = 'Possible' THEN 'Possibly remote'         
   -- WHEN ROTM.DisplayText = 'Temporary' THEN 'Temporarily remote'         
   -- WHEN ROTM.DisplayText = 'Partial' THEN 'Partially remote'         
   -- ELSE ''         
   --END)          
   ,RemoteOptionTypeName=ROTM.DisplayCaption          
     ,JT.JobTitleText         
     ,RD.CreatedDate         
     ,RM.RequirementOpenDate         
     ,RequirementDuration=CASE WHEN RM.JobTypeID = 5 THEN 'Permanent'         
    ELSE ISNULL(RM.RequirementDuration, '0')         
   END          
     ,RR.BillRateFromClient         
     ,RR.PayRateToCandidate         
     ,RM.RequirementCloseTentativeDate         
     ,RM.RequirementJobDescription         
     ,RequirementJobDescriptionText=REPLACE(REPLACE(REPLACE(dbo.Udf_SC_StripHTML(RM.RequirementJobDescription), '&amp;', ''), '&nbsp;', ''), '\r\n', '')         
     ,S.SelectionID         
     ,RequirementCityName=CM.CityName         
     ,RequirementState=SM.StateShortName         
     ,RequirementZipcode=ZCM.ZIPCode              
     ,SM.StateName         
     ,RequirementAddress=COALESCE(CM.CityName + ', ', '') + COALESCE(SM.StateShortName + ' ', '') + ISNULL(ZCM.ZIPCode, '')               
     ,ZCM.Latitude         
     ,ZCM.Longitude         
           ,UPPER(ISNULL(NULLIF(RST.RequirementShiftTimingFrom, '') + ' To ' + RST.RequirementShiftTimingTo, '')) AS ShiftTimeOne         
     --      ,UPPER(ISNULL(NULLIF(RST.RequirementSecondShiftTimingFrom, '') + ' To ' + RST.RequirementSecondShiftTimingTo, '')) AS ShiftTimeTwo         
     --      ,UPPER(ISNULL(NULLIF(RST.RequirementThirdShiftTimingFrom, '') + ' To ' + RST.RequirementThirdShiftTimingTo, '')) AS ShiftTimeThree         
     ,StatusName=CASE         
    WHEN ACM.ActionID IN (1, 2) THEN 'Applied'         
    WHEN ACM.ActionID = 3 THEN 'Submission'         
    WHEN ACM.ActionID = 4 THEN 'Shortlisted'         
    WHEN ACM.ActionID = 5 THEN 'Interview'         
    WHEN ACM.ActionID = 6 THEN 'Offer Received'         
    WHEN ACM.ActionID = 7 THEN 'Hired'         
    WHEN ACM.ActionID = 8 THEN 'Not Selected'         
    ELSE ''         
   END          
     ,CTM.CategoryName         
     ,JobPostDuration=CASE         
    WHEN DATEDIFF(MM, RM.CreatedDate, GETDATE()) > 12 THEN CONVERT(VARCHAR(20), RM.CreatedDate, 107)         
    WHEN DATEDIFF(MM, RM.CreatedDate, GETDATE()) > 8 THEN '8 Month ago'         
    WHEN DATEDIFF(MM, RM.CreatedDate, GETDATE()) > 6 THEN '6 Month ago'         
    WHEN DATEDIFF(MM, RM.CreatedDate, GETDATE()) > 4 THEN '4 Month ago'         
    WHEN DATEDIFF(MM, RM.CreatedDate, GETDATE()) > 2 THEN '2 Month ago'         
    WHEN DATEDIFF(MM, RM.CreatedDate, GETDATE()) > 1 THEN '1 Month ago'         
    WHEN DATEDIFF(DD, RM.CreatedDate, GETDATE()) > 15 THEN '15 Days ago'         
    WHEN DATEDIFF(DD, RM.CreatedDate, GETDATE()) > 7 THEN '7 Days ago'         
    WHEN DATEDIFF(DD, RM.CreatedDate, GETDATE()) > 1 THEN '1 Days ago'         
    WHEN DATEDIFF(DD, RM.CreatedDate, GETDATE()) <= 1 THEN 'Today'         
   END         
     ,ShareUrl=(SELECT URLName FROM dbo.WebsiteURL WITH(NOLOCK) WHERE URLID = 2)+ LTRIM(STR(RM.RequirementID))              
     ,RM.ClientID         
     ,LMS.TalentChannelID        
     ,CandidateApplied=Applied.CandidateApplied         
     ,Client.ClientName         
     ,JobActivityDate=FORMAT(ViewJob.JobActivityDate, 'MMM dd, yyyy')          
     ,SavedJob.UserRequirementActivityTxnID         
     ,JType.JobTypeText         
     ,CandidateID=@CandidateID         
     ,ClientReferralTxn.ReferralClientID         
     ,COUNT(1) OVER () TotalCount         
  FROM #BasicKeywordsRequirement k         
  INNER JOIN #BasicCountryRequirement c on c.RequirementID=k.RequirementID         
  INNER JOIN #BasicRemoteRequirement rmt on rmt.RequirementID=k.RequirementID         
  INNER JOIN #BasicCategoryRequirement cat on cat.RequirementID=k.RequirementID         
  INNER JOIN #BasicEmployerRequirement emp on emp.RequirementID=k.RequirementID         
  INNER JOIN #BasicRadiusRequirement rad on rad.RequirementID=k.RequirementID         
  INNER JOIN RequirementMaster RM WITH (NOLOCK) ON k.RequirementID = RM.RequirementID         
  LEFT JOIN ClientMaster Client WITH(NOLOCK) ON Client.ClientID=RM.ClientID         
  LEFT JOIN JobTypeMaster JType WITH(NOLOCK) ON JType.JobTypeID=RM.JobTypeID         
  LEFT OUTER JOIN RequirementLocation RL WITH (NOLOCK) ON RM.RequirementID = RL.RequirementID         
  LEFT OUTER JOIN AddressMASter AM WITH (NOLOCK) ON RL.AddressID = AM.AddressID         
  LEFT OUTER JOIN ZIPCodeMASter ZCM WITH (NOLOCK) ON AM.ZIPCodeID = ZCM.ZIPCodeID         
  LEFT OUTER JOIN CityMaster CM WITH (NOLOCK) ON ZCM.CityID = CM.CityID         
  LEFT OUTER JOIN StateMaster SM WITH (NOLOCK) ON CM.StateID = SM.StateID         
  LEFT OUTER JOIN JobTitleMASter JT WITH (NOLOCK) ON RM.JobTitleID = JT.JobTitleID         
  LEFT OUTER JOIN RequirementDates RD WITH (NOLOCK) ON RD.RequirementID = RM.RequirementID         
  LEFT OUTER JOIN RequirementRate RR WITH (NOLOCK) ON RR.RequirementID = RM.RequirementID         
  LEFT OUTER JOIN Selection S WITH (NOLOCK) ON S.RequirementID = RM.RequirementID AND S.CandidateID = @CandidateID         
  LEFT OUTER JOIN SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID         
  LEFT OUTER JOIN ActionMaster ACM WITH (NOLOCK) ON ACM.ActionID = SS.ActionID         
  LEFT OUTER JOIN CategoryMaster CTM WITH (NOLOCK) ON CTM.CategoryID = RM.CategoryID         
  LEFT OUTER JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID         
  LEFT OUTER JOIN UserMaster UM WITH (NOLOCK) ON RUT.TeamLead = UM.UserID         
  LEFT OUTER JOIN SupportProviderMaster COM WITH (NOLOCK) ON COM.SupportProviderID = UM.SupportProviderID    
  LEFT JOIN LinkedServerMAster LMS WITH(NOLOCK) ON LMS.CompanyID=RM.CompanyID
  LEFT OUTER JOIN RemoteOptionTypeMaster ROTM WITH (NOLOCK) ON ROTM.RemoteOptionTypeID = RM.RemoteOptionTypeID          
        LEFT OUTER JOIN RequirementPriorityTxn RPT WITH (NOLOCK) ON RM.RequirementID = RPT.RequirementID         
        LEFT JOIN (SELECT RST.RequirementID,RequirementShiftTimingID=MIN(RequirementShiftTimingID)  FROM RequirementShiftTimings RST WITH (NOLOCK)          
   INNER JOIN #BasicSearchRequirement TT         
    ON TT.RequirementID = RST.RequirementID         
   GROUP BY RST.RequirementID             
   )ShiftTime ON ShiftTime.RequirementID=RM.RequirementID         
  LEFT JOIN RequirementShiftTimings RST WITH (NOLOCK) ON RST.RequirementShiftTimingID = ShiftTime.RequirementShiftTimingID         
  LEFT JOIN (SELECT S.RequirementID,COUNT(S.CandidateID) AS CandidateApplied FROM Selection S WITH(NOLOCK)         
   INNER JOIN CandidateMaster CM WITH(NOLOCK)         
    ON CM.CandidateID=S.CandidateID          
   INNER JOIN SupportProviderCandidateConnection CCM WITH(NOLOCK)         
    ON CCM.CandidateID=S.CandidateID         
   WHERE CCM.SupportProviderID=@SupportProviderID AND CCM.IsActive=1 -- Connected with Support Provider         
   GROUP BY S.RequirementID         
   ) Applied ON Applied.RequirementID=RM.RequirementID         
  LEFT JOIN (SELECT MAX(JobActivityDate) as JobActivityDate,RequirementID FROM UserRequirementActivityTxn act WITH(NOLOCK)         
   WHERE UserID=@UserID AND JobActivityTypeID=4 --Viewed Job         
   GROUP BY RequirementID)  ViewJob ON ViewJob.RequirementID=RM.RequirementID         
  LEFT JOIN (SELECT MAX(UserRequirementActivityTxnID) as UserRequirementActivityTxnID,RequirementID FROM UserRequirementActivityTxn act WITH(NOLOCK)         
   WHERE UserID=@UserID AND JobActivityTypeID=2 --Saved Job         
   GROUP BY RequirementID)  SavedJob ON SavedJob.RequirementID=RM.RequirementID         
  LEFT JOIN (         
   SELECT  MAX(ClientID) as ReferralClientID          
      FROM ClientReferralTxn CRT WITH(NOLOCK)         
      INNER JOIN ClientReferralStatusTxn CRST WITH(NOLOCK)         
       ON CRT.ClientReferralTxnId=CRST.ClientReferralTxnId         
      WHERE CRT.ReferredByCompanyID=@SupportProviderID         
      AND CRT.IsActive=1 -- associate employer status active         
      AND CRST.AssociatedEmployerStatusMasterID=1--Approved         
      GROUP BY ClientID         
  )ClientReferralTxn ON ClientReferralTxn.ReferralClientID =RM.ClientID         
  ORDER BY ISNULL(RequirementOpenDate,RM.CreatedDate) DESC         
  OFFSET @FirstRec ROWS FETCH NEXT @PageSize ROWS ONLY         
          
  --drop table          
  DROP TABLE #BasicSearchRequirement;         
  DROP TABLE #AssociateClient         
         
  DROP TABLE #BasicKeywordsRequirement          
  DROP TABLE #BasicCountryRequirement          
  DROP TABLE #BasicRemoteRequirement          
  DROP TABLE #BasicCategoryRequirement         
  DROP TABLE #BasicEmployerRequirement         
  DROP TABLE #BasicRadiusRequirement         
         
           
 END TRY         
 BEGIN CATCH         
  EXEC dbo.uspErrorHandling;         
 END CATCH;         
END;

GO

