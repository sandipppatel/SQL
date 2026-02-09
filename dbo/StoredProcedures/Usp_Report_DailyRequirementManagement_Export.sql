CREATE PROCEDURE [Usp_Report_DailyRequirementManagement_Export]   
    
    /*    
Author  : Brajesh Kumar    
Creared ON. : 09/05/2022    
Description : Requirement Management............    
Parameter : Exec [dbo].[Usp_Report_DailyRequirementManagement_Export]     
    @PageNo  = 1,    
    @PageSize  = 100,    
    @ClientID  = 0,    
    @@RequirementID  = 0,    
    @StartDate  = '01/01/2015',    
    @EndDate = '12/31/2015',     
    @CurrentAll BIT =     
-- Change History    
--Sr.No  Updated date  Updated By  Description     
-- 1.  17 Jul 2023   Brijesh   added country parameter for CAB 9698     
-- 2.  02-Aug-2023   Brijesh           Added requirement location fiels, CAB 9755    
-- 3.  11-Sep-2023   Brijesh          CAB 9849 (changes for Candidate visibility feature)    
-- 4.   03-Oct-2023          Brijesh             CAB 9849 - changed checkcompanyrestriction function param    
    
*/    
    @PageNo INT = 1,    
    @PageSize INT = 20,    
    @ClientID INT = NULL,    
    @RequirementID INT = NULL,  --10426    
    @StartDate DATETIME = NULL, --N'01/01/2014'    
    @EndDate DATETIME = NULL,   --N'01/15/2014'    
 @CurrentAll BIT = 0    
   ,@CountryID INT = 0,   
    @CompanyID INT = 0
    ,@UserID INT = 0    
AS    
BEGIN    
    BEGIN TRY    
        ---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED    
        SET NOCOUNT ON;    
        DECLARE @cnt INT = 1;    
        IF @PageSize IS NULL    
            SET @PageSize = 20;    
        DECLARE @firstRecord INT;    
        SET @firstRecord = (@pageNo - 1) * @pageSize;    
        IF @StartDate IS NULL    
        BEGIN    
            SET @StartDate = DATEADD(dd, 0, DATEDIFF(dd, 90, GETDATE()));    
        END;    
        IF @EndDate IS NULL    
        BEGIN    
            SET @EndDate = GETDATE();    
        END;    
        IF @RequirementID = 0    
        BEGIN    
            SET @RequirementID = NULL;    
        END;    
        --==============select requirement based on param================    
        IF OBJECT_ID('tempdb..#TempReq') IS NOT NULL    
        BEGIN    
            DROP TABLE #TempReq;    
        END;    
        CREATE TABLE #TempReq (RequirementID INT);    
    
        --================end of selection==================    
        ---=================================================    
      IF @RequirementID IS NULL    
        BEGIN    
            Insert into #TempReq    
     SELECT RM.RequirementID    
      FROM RequirementMaster RM WITH (NOLOCK)    
      INNER JOIN  RequirementDates RD WITH (NOLOCK) ON rD.RequirementID= RM.RequirementID    
      LEFT OUTER JOIN ClientMaster CM WITH (NOLOCK) ON CM.ClientID = RM.ClientID    
      INNER JOIN (    
       SELECT DISTINCT RequirementID    
       FROM Selection S WITH (NOLOCK)    
       INNER JOIN SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID    
       INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = S.SelectionID    
       WHERE MS.ActionTaken >= 4    
       ) AS ExisSelection ON ExisSelection.RequirementID = RM.RequirementID    
       INNER JOIN vw_RequirementLocation RL WITH(NOLOCK) ON RL.RequirementID=RM.RequirementID    
          WHERE Rm.CompanyID=@CompanyID and   
		  RM.ClientID = case when @ClientID=0 then rm.ClientID else ISNULL(@ClientID, RM.ClientID) end    
       and ((@CurrentAll=0 AND RD.ModifiedDate BETWEEN @StartDate AND @EndDate) OR (@CurrentAll=1 AND 1=1))    
        AND ((@CountryId > 0 AND RL.CountryID = @CountryId ) OR (@CountryId = 0 AND 1=1))    
             
        END;    
        ELSE    
        BEGIN    
            INSERT INTO #TempReq    
            SELECT RequirementID    
            FROM RequirementMaster RM WITH (NOLOCK)    
            WHERE RM.RequirementID = @RequirementID and Rm.CompanyID=@CompanyID;    
        END;    
        ---=================================================    
        ---=================================================    
         
            IF (@RequirementID IS NULL)    
            BEGIN    
            SELECT RM.RequirementID,RM.RequirementCode,CM.ClientName,JTM.JobTitleText,JM.JobTypeText    
   , COALESCE(ReqLocation.City+', ', '')+COALESCE(ReqLocation.StateShortName+', ', '')+ISNULL(ReqLocation.CountryShortName, '') AS JobLocation,    
   --CTM.CityName+', '+STM.StateShortName AS JobLocation,    
   (SELECT ISNULL(DepartmentName, '') FROM DepartmentMaster WITH (NOLOCK) WHERE DepartmentID = RM.DepartmentID) AS Department    
   ,(case when JM.JobTypeID != 5 then isnull(RR.BillRateFromClient, 0) else 0 end) AS BillRateFromClient    
   ,(case when JM.JobTypeID != 5 then isnull(RR.PayRateToCandidate, 0) else 0 end) AS PayRateToCandidate    
     ,(case when JM.JobTypeID = 5 then isnull(RR.PayRateToCandidate, 0) else 0 end) AS Salary    
     ,convert(VARCHAR(15), isnull(RD.CreatedDate, getdate()), 101) AS CreatedDate    
     ,RM.Slots,RM.PositionsOpened, ActualSubmission=(SELECT count(0) FROM Selection  S WITH(NOLOCK)     
         INNER JOIN MultipleSelection MS WITH(NOLOCK) ON MS.SelectionID=S.SelectionID     
         INNER JOIN SingleSelection SS WITH(NOLOCK) on MS.SelectionId = SS.SelectionID    
         INNER JOIN SubmissionTXN sTxn WITH(NOLOCK) ON sTxn.MultipleSelectionID=MS.MultipleSelectionID    
         INNER JOIN SubmissionMaster SM WITH(NOLOCK) ON SM.SubmissionID=sTxn.SubmissionID     
         WHERE S.RequirementID=RM.RequirementID -- AND SM.SubmissionStatus=2     
         AND SS.ActionID Not IN (8,9,10) AND MS.ActionTaken >= 3)    
     ,FillStatus = (CASE WHEN (CASE WHEN RST.StatusID = 8 THEN 1 ELSE 0 END) = 1 THEN 'Filled' ELSE 'Pending' END)    
     ,isnull(umAMTxn.DisplayUserName, '--') AS AccountManager,(SELECT isnull(umRCTxn.DisplayUserName, '--') FROM UserMaster umRCTxn WITH (NOLOCK)    
     LEFT OUTER JOIN RequirementUserTxn ruTxn WITH (NOLOCK) ON ruTxn.RequirementID = RM.RequirementID    
       WHERE umRCTxn.UserID = ruTxn.ResourceCoordinator    
    ) AS ResourceCoordinator       
    FROM #TempReq TT    
    INNER JOIN RequirementMaster RM WITH (NOLOCK) ON TT.RequirementID = RM.RequirementID    
    --INNER JOIN Selection S WITH (NOLOCK) ON TT.RequirementID = S.RequirementID    
    --INNER JOIN SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID    
    LEFT OUTER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = RM.JobTitleID    
    LEFT OUTER JOIN ClientMaster CM WITH (NOLOCK) ON CM.ClientID = RM.ClientID    
    INNER JOIN JobTypeMaster JM WITH(NOLOCK) ON JM.JobTypeID = RM.JobTypeID    
    INNER JOIN vw_RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID          
    INNER JOIN AddressMaster ADM WITH (NOLOCK) ON ADM.AddressID = ReqLocation.AddressID    
    INNER JOIN ZIPCodeMaster ZM WITH (NOLOCK) ON ZM.ZIPCodeID = ADM.ZIPCodeID    
    INNER JOIN CityMaster CTM WITH (NOLOCK) ON CTM.CityID = ZM.CityID    
    INNER JOIN StateMaster STM WITH (NOLOCK) ON STM.StateID = CTM.StateID    
    LEFT OUTER JOIN RequirementRate RR WITH (NOLOCK) ON RR.RequirementID = RM.RequirementID    
    LEFT OUTER JOIN RequirementDates RD WITH (NOLOCK) ON Rm.RequirementID = Rd.RequirementID    
    INNER JOIN RequirementStatusTxn RST WITH(NOLOCK) ON RST.RequirementID = RM.RequirementID    
    LEFT OUTER JOIN RequirementUserTxn rmUserTxn WITH (NOLOCK) ON rmUserTxn .RequirementID = RM.RequirementID    
    LEFT OUTER JOIN UserMaster umAMTxn WITH (NOLOCK) ON umAMTxn.UserID = rmUserTxn.AccountManager    
    END;    
    ELSE    
    BEGIN    
        SELECT case when dbo.UDF_CheckCompanyRestriction(3,cm.CandidateID, @UserID, S.RequirementID) = 0 then isnull(CM.FirstName, '') + ' ' + isnull(CM.LastName, '') else CM.CandidateCode end AS CandidateName    
     ,case when dbo.UDF_CheckCompanyRestriction(3,cm.CandidateID, @UserID, S.RequirementID
) = 0 then CM.Email else '-' end as Email,case when dbo.UDF_CheckCompanyRestriction(3,cm.CandidateID, @UserID, S.RequirementID) = 0 then 'Home: ' + isnull(CM.Home,'-
  
') +', Mobile: '+isnull(CM.Mobile,'-')     
     +', Fax: '+ isnull(CM.Fax,'-') +', Work: '+isnull(CM.Work,'-') else '-' end as Contact,(CASE WHEN MS.ActionTaken = 7    
       THEN OAM.BillRateFromClient     
       ELSE CASE WHEN MS.ActionTaken = 6  THEN ORM.BillRateFromClient    
        ELSE CASE WHEN MS.ActionTaken = 2 THEN PM.Amount    
          ELSE SM.BillRateFromClient END END    
      END) AS BillRateFromClient    
     ,(CASE  WHEN MS.ActionTaken = 7  THEN OAM.PayRateToCandidate ELSE CASE  WHEN MS.ActionTaken = 6 THEN ORM.PayRateToCandidate ELSE CASE     
          WHEN MS.ActionTaken = 2  THEN PM.Amount  ELSE SM.BillRateFromClient    
          END  END    
      END) AS PayRateToCandidate,    
      (CASE WHEN 1=2 THEN (CASE  WHEN MS.ActionTaken = 7 THEN OAM.PayRateToCandidate ELSE CASE WHEN MS.ActionTaken = 6    
       THEN ORM.PayRateToCandidate ELSE CASE WHEN MS.ActionTaken = 2  THEN PM.Amount  ELSE SM.BillRateFromClient    
        END  END END) ELSE 0 END) AS Salary,PTM.PayRateTypeText as PayRateType ,(SELECT max(ActionTakenDate)    
      FROM MultipleSelection WITH (NOLOCK)    
      WHERE SelectionID = S.SelectionID    
       AND ActionTaken = SS.ActionID    
      ) AS ActionTakenDate,AM.ActionName,isnull((    
       SELECT UM.DisplayUserName    
       FROM MultipleSelection MS WITH (NOLOCK)    
       INNER JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID = MS.UserID    
       WHERE SelectionID = S.SelectionID    
        AND ActionTaken = SS.ActionID    
       ), '') AS ActionBy     
    FROM #TempReq TT    
    INNER JOIN RequirementMaster rm ON TT.RequirementID = RM.RequirementID    
    INNER JOIN JobTypeMaster JM WITH(NOLOCK) ON JM.JobTypeID = RM.JobTypeID    
    INNER JOIN Selection S WITH (NOLOCK) ON TT.RequirementID = S.RequirementID    
    INNER JOIN SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID    
    LEFT OUTER JOIN RequirementRate RR WITH (NOLOCK) ON RR.RequirementID = RM.RequirementID    
    INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = S.SelectionID    
     AND MS.ActionTaken = CASE     
      WHEN SS.ActionID = 4    
       OR SS.ActionID = 5    
       OR SS.ActionID = 9    
       OR SS.ActionID = 10    
       THEN 3    
      ELSE CASE     
        WHEN SS.ActionID = 8    
         THEN 2    
        ELSE SS.ActionID    
        END    
      END    
    LEFT OUTER JOIN ProspectiveTXN pTxn WITH (NOLOCK) ON pTxn.MultipleSelectionID = MS.MultipleSelectionID    
    LEFT OUTER JOIN ProspectiveMaster PM WITH (NOLOCK) ON PM.ProspectiveID = pTxn.ProspectiveID    
    LEFT OUTER JOIN SubmissionTXN sTxn WITH (NOLOCK) ON sTxn.MultipleSelectionID = MS.MultipleSelectionID    
    LEFT OUTER JOIN SubmissionMaster SM WITH (NOLOCK) ON SM.SubmissionID = sTxn.SubmissionID    
    LEFT OUTER JOIN OfferAcceptedTXN ocTxn WITH (NOLOCK) ON ocTxn.MultipleSelectionID = MS.MultipleSelectionID    
    LEFT OUTER JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON ocTxn.OfferAcceptedID = OAM.OfferAcceptedID    
    LEFT OUTER JOIN OfferReceivedTXN rcTxn WITH (NOLOCK) ON rcTxn.MultipleSelectionID = MS.MultipleSelectionID    
    LEFT OUTER JOIN OfferReceivedInformation ORM WITH (NOLOCK) ON orm.OfferReceivedID = rcTxn.OfferReceivedID    
    LEFT OUTER JOIN ActionMaster AM WITH (NOLOCK) ON AM.ActionID = SS.ActionID    
    LEFT OUTER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = S.CandidateID    
    LEFT OUTER JOIN PayRateTypeMaster PTM WITH (NOLOCK) ON PTM.PayRateTypeID=    
     CASE WHEN MS.ActionTaken = 7    
      THEN OAM.PayRateTypeID    
     ELSE CASE WHEN MS.ActionTaken = 6    
      THEN ORM.PayRateTypeID    
     ELSE CASE WHEN MS.ActionTaken = 2    
       THEN PM.PayRateID    
     ELSE SM.PayRateTypeID    
       
  END    
      END    
     END         
    WHERE isnull(SS.ActionID, 0) >= 3 and RM.RequirementID=@RequirementID    
    END;    
        ---=================================================    
        DROP TABLE #TempReq    
        SET NOCOUNT OFF;    
    END TRY    
    BEGIN CATCH    
        EXEC uspErrorHandling;    
    END CATCH;    
END;

GO

