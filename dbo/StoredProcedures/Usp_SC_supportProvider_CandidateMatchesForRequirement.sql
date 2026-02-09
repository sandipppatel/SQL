
CREATE PROCEDURE[Usp_SC_supportProvider_CandidateMatchesForRequirement]     
/*--------------------------------------------------------------     
Author  : Shilpa Kulkarni    
Created On : 13 AUG 2024    
Description : Candidate serch for requirement     
Parameters : 
exec Usp_SC_supportProvider_CandidateMatchesForRequirement @RequirementID=53068,@CandidateName=NULL,@CountryId=1,@ZipCodeLocation=NULL,
@StateLocation=NULL,@CityLocation=NULL,@CompanyID=1,@UserID=104562,@SupportProviderID=4572
---------------------------------------------------------------------*/     
@RequirementID INT,     
@CandidateName varchar(100),     
@CountryId INT ,     
@CompanyID INT ,    
@UserID INT = 0,     
@ZipCodeLocation varchar(100) ,     
@StateLocation varchar(100) ,     
@CityLocation varchar(100) ,    
@SupportProviderID INT    
AS     
BEGIN     
 BEGIN TRY     
  SET NOCOUNT ON     
  DECLARE      
       @SCNT INT = 1          
      ,@IsFilter BIT = 0;     
     
        IF @ZipCodeLocation IS NULL OR @ZipCodeLocation = '0' OR @ZipCodeLocation = ''     
   BEGIN     
    SET @ZipCodeLocation = NULL;     
   END     
   ELSE     
   BEGIN     
    SET @IsFilter = 1;     
   END;     
     
   CREATE TABLE #CandidateSearch (CandidateID INT);     
   CREATE TABLE #TempCandidateIDs (CandidateID INT);     
      
   IF @UserID>0     
    BEGIN     
     INSERT INTO #CandidateSearch(CandidateID)     
     SELECT distinct C.CandidateID     
     FROM vw_SC_CandidateBasicDetail C WITH (NOLOCK)      
     INNER JOIN SupportProviderCandidateConnection CCM WITH (NOLOCK)      
    ON C.CandidateID = CCM.CandidateID and CCM.IsActive = 1     
     INNER JOIN SupportProviderCandidateAssignTxn AT WITH (NOLOCK)      
       ON AT.CandidateID =C.CandidateID  and At.UserID = @UserID      
           WHERE CCM.SupportProviderID = @SupportProviderID      
     AND At.UserID = @UserID          
    END     
   ELSE      
     BEGIN     
           INSERT INTO #CandidateSearch(CandidateID)     
           SELECT distinct C.CandidateID     
           FROM vw_SC_CandidateBasicDetail C WITH (NOLOCK)      
           INNER JOIN SupportProviderCandidateConnection CCM WITH (NOLOCK)      
               ON C.CandidateID = CCM.CandidateID      
     AND CCM.IsActive = 1     
           WHERE CCM.SupportProviderID = @SupportProviderID      
     END     
     
	 
     --==========================================================     
  --By Location     
  --==========================================================     
  IF (@CountryID IS NOT NULL AND @CountryID > 0)     
   BEGIN     
    print 'country'     
    IF @StateLocation IS NULL AND @CityLocation IS NULL AND @ZipCodeLocation IS NULL     
     BEGIN      
      INSERT INTO #CandidateSearch(CandidateID)     
      SELECT CM.CandidateID     
      FROM vw_SC_CandidateBasicDetail CM WITH (NOLOCK)     
      INNER JOIN #CandidateSearch tmp      
       ON tmp.CandidateID=CM.CandidateID     
                        Inner JOIN CandidateMaster M WITH (NOLOCK)     
          ON M.CandidateID = CM.CandidateID     
      --INNER JOIN CandidateContactTxn CL WITH (NOLOCK)     
      -- ON CL.CandidateID = CM.CandidateID     
      --INNER JOIN vw_SC_AddressDetail RCL WITH(NOLOCK)     
      -- ON RCL.AddressID=CL.AddressID     
      WHERE M.CountryID=@CountryID     
     END     
    ELSE     
     BEGIN     
      INSERT INTO #CandidateSearch(CandidateID)     
      SELECT CM.CandidateID     
      FROM vw_SC_CandidateBasicDetail CM WITH (NOLOCK)     
      INNER JOIN #CandidateSearch tmp      
       ON tmp.CandidateID=CM.CandidateID     
      INNER JOIN CandidateContactTxn CL WITH (NOLOCK)     
       ON CL.CandidateID = CM.CandidateID     
      INNER JOIN vw_SC_AddressDetail RCL WITH(NOLOCK)     
       ON RCL.AddressID=CL.AddressID     
      INNER JOIN (     
       SELECT ZIPCodeID     
       FROM vw_SC_ZIPCodeMasterDetail ZCM WITH(NOLOCK)     
        WHERE ZCM.CountryID=@CountryID AND ZCM.StateID IN (SELECT DATA FROM dbo.Udf_SC_Split(@StateLocation, ','))     
       UNION      
       SELECT ZIPCodeID     
       FROM vw_SC_ZIPCodeMasterDetail ZCM WITH(NOLOCK)     
        WHERE ZCM.CountryID=@CountryID AND ZCM.CityID IN (SELECT DATA FROM dbo.Udf_SC_Split(@CityLocation, ','))     
       UNION      
       SELECT ZIPCodeID     
       FROM ZIPCodeMaster ZCM WITH(NOLOCK)     
       WHERE ZCM.ZIPcodeID IN (SELECT DATA FROM dbo.Udf_SC_Split(@ZipCodeLocation, ','))     
      )x on x.ZIPCodeID=RCL.ZIPCodeID         
         	print (109)
     END     
    SET @SCNT = @SCNT + 1;     
   END     
  ELSE     
   BEGIN     
    DECLARE @FilterLocation INT=0     
    IF @StateLocation IS NOT NULL OR  @StateLocation IS NOT NULL OR @ZipCodeLocation IS NOT NULL     
     BEGIN     
      SET @FilterLocation=1     
     END     
         
    IF(@FilterLocation=1)     
	print (122)
     BEGIN              
      INSERT INTO #CandidateSearch(CandidateID)     
      SELECT DISTINCT CM.CandidateID     
      FROM vw_SC_CandidateBasicDetail CM WITH (NOLOCK)     
      INNER JOIN #CandidateSearch tmp      
       ON tmp.CandidateID=CM.CandidateID     
      INNER JOIN CandidateContactTxn CL WITH (NOLOCK)     
       ON CL.CandidateID = CM.CandidateID     
      INNER JOIN vw_SC_AddressDetail RCL WITH(NOLOCK)     
       ON RCL.AddressID=CL.AddressID     
      INNER JOIN (     
       SELECT ZIPCodeID     
       FROM vw_SC_ZIPCodeMasterDetail ZCM WITH(NOLOCK)     
        WHERE ZCM.StateID IN (SELECT DATA FROM dbo.Udf_SC_Split(@StateLocation, ','))     
       UNION      
       SELECT ZIPCodeID     
       FROM vw_SC_ZIPCodeMasterDetail ZCM WITH(NOLOCK)     
        WHERE  ZCM.CityID IN (SELECT DATA FROM dbo.Udf_SC_Split(@CityLocation, ','))     
       UNION      
       SELECT ZIPCodeID     
       FROM ZIPCodeMaster ZCM WITH(NOLOCK)     
       WHERE ZCM.ZIPcodeID IN (SELECT DATA FROM dbo.Udf_SC_Split(@ZipCodeLocation, ','))     
      )x on x.ZIPCodeID=RCL.ZIPCodeID      
      SET @SCNT = @SCNT + 1;     
     END     
   END     
  
      --==========================================================     
      --by Candidate Name     
      --==========================================================       
     IF LEN(@CandidateName)>0     
   BEGIN        
       INSERT INTO #CandidateSearch(CandidateID)     
    SELECT CM.CandidateID     
    FROM vw_SC_CandidateBasicDetail CM WITH (NOLOCK)     
    INNER JOIN #CandidateSearch tmp      
     ON tmp.CandidateID=CM.CandidateID     
          WHERE CM.CandidateName like '%'+@CandidateName+'%'     
              
          SET @SCNT = @SCNT + 1;     
   END                    
       
  ;WITH CTE AS (SELECT ROW_NUMBER() OVER (PARTITION BY CandidateID ORDER BY CandidateID) RN     
   ,CandidateID      
   FROM #CandidateSearch     
  )       
          
  INSERT INTO #TempCandidateIDs (CandidateID)     
     SELECT CTE.CandidateID      
  FROM CTE     
      WHERE RN = @SCNT     

   IF @UserID > 0     
     BEGIN     

        SELECT     
         Isnull(CM.FirstName,'')+ISNUll(' '+CM.LastName,'')     
          CandidateName,     
         C.CandidateID,     
         S.SelectionDate as ApplicationDate,     
         Isnull( cspTxn.SupportProviderID,0) AppliedByProvider,     
         Isnull( CS.AppliedByCandidate,0) AppliedByCandidate,     
         C.CityName,     
         C.StateName,     
         C.ZIPCode,     
         COALESCE  (CM.ClientID , 0) ClientID,     
         CL.ClientName,     
         CM.OtherClientJobRestrictTime     
     FROM #TempCandidateIDs CD       
     Inner JOIN vw_SC_CandidateBasicDetail C WITH (NOLOCK)       
       ON C.CandidateID = CD.CandidateID     
     Inner JOIN CandidateMaster CM WITH (NOLOCK)      
             ON CM.CandidateID =C.CandidateID     
           INNER JOIN SupportProviderCandidateConnection CCM WITH (NOLOCK)      
       ON C.CandidateID = CCM.CandidateID and CCM.IsActive = 1 and CCM.SupportProviderID =@SupportProviderID     
           LEFT JOIN ClientMaster CL WITH (NOLOCK)      
             ON CL.ClientID =CM.ClientID      
     Inner JOIN SupportProviderCandidateAssignTxn AT WITH (NOLOCK)      
             ON AT.CandidateID =C.CandidateID  and At.UserID = @UserID    
     LEFT JOIN Selection S WITH (NOLOCK)      
             ON s.CandidateID =C.CandidateID and s.RequirementID = @RequirementID     
           LEFT JOIN MultipleSelection MS WITH (NOLOCK)      
        ON MS.SelectionID = S.SelectionID and Ms.ActionTaken = 2     
     LEFT JOIN CandidateSelfApplied CS WITH (NOLOCK)      
       ON CS.MultipleSelectionID = Ms.MultipleSelectionID     
                LEFT JOIN CandidateAppliedBySupportProviderTxn cspTxn    
            --    ON CCM.SupportProviderID = cspTxn.SupportProviderID    
             ON mS.SelectionID = cspTxn.SelectionID    
        END     
   ELSE     
     BEGIN     
        SELECT     
        Isnull(CM.FirstName,'')+ISNUll(' '+CM.LastName,'')     
        CandidateName,     
        C.CandidateID,     
        S.SelectionDate as ApplicationDate,     
        Isnull( cspTxn.SupportProviderID,0) AppliedByProvider,     
        Isnull( CS.AppliedByCandidate,0) AppliedByCandidate,     
        C.CityName,     
        C.StateName,     
        C.ZIPCode,     
        COALESCE  (CM.ClientID , 0) ClientID,     
        CL.ClientName,     
        CM.OtherClientJobRestrictTime     
     FROM #TempCandidateIDs CD       
     Inner JOIN vw_SC_CandidateBasicDetail C WITH (NOLOCK)       
       ON C.CandidateID = CD.CandidateID     
     Inner JOIN CandidateMaster CM WITH (NOLOCK)      
             ON CM.CandidateID =C.CandidateID     
           INNER JOIN SupportProviderCandidateConnection CCM WITH (NOLOCK)      
       ON C.CandidateID = CCM.CandidateID and CCM.IsActive = 1    
           LEFT JOIN ClientMaster CL WITH (NOLOCK)      
             ON CL.ClientID =CM.ClientID       
     LEFT JOIN Selection S WITH (NOLOCK)      
             ON s.CandidateID =C.CandidateID and s.RequirementID = @RequirementID     
           LEFT JOIN MultipleSelection MS WITH (NOLOCK)      
       ON MS.SelectionID = S.SelectionID and Ms.ActionTaken = 2     
     LEFT JOIN CandidateSelfApplied CS WITH (NOLOCK)      
       ON CS.MultipleSelectionID = Ms.MultipleSelectionID    
                LEFT JOIN CandidateAppliedBySupportProviderTxn cspTxn    
                --ON CCM.SupportProviderID = cspTxn.SupportProviderID    
            ON mS.SelectionID = cspTxn.SelectionID    
        END     
     
  DROP TABLE #CandidateSearch     
        DROP TABLE #TempCandidateIDs     
  SET NOCOUNT OFF     
 END TRY     
 BEGIN CATCH     
  EXEC uspErrorHandling     
 END CATCH;     
END

GO

