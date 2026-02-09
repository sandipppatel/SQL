CREATE PROCEDURE[dbo].[Usp_Report_RequirementManagement]         
/*          
Author  : Haresh           
Creared ON. : 30/09/2015          
Description : Requirement Management............          
Parameter : Exec [dbo].[Usp_Report_RequirementManagement]           
          
-- Change History          
--Sr.No  Updated date  Updated By  Description           
-- 1.  04-May-2022   Brijesh   Added @CurrentAll param to get all active record (without period)          
-- 2.  10-May-2022   Brijesh   Added jobtypeid in select cmd          
-- 3.  17-Jul-2023   Brijesh   added country parameter for CAB 9698          
-- 4.  02-Aug-2023   Brijesh           Added requirement location fiels, CAB 9755          
-- 5.  11-Sep-2023   Brijesh          CAB 9849 (changes for Candidate visibility feature)          
-- 6.  03-Oct-2023   Brijesh             CAB 9849 - changed checkcompanyrestriction function param  
-- 7.  18/07/2025  Srishti Gaur  Changed the page size as it only fetch 10 records on export  
*/          
  -- DECLARE 
    @PageNo INT = 1,        
    @PageSize INT = 0,        
    @ClientID INT = 0,        
    @RequirementID INT = NULL,  --10426        
    @StartDate DATETIME = NULL, --N'01/01/2014'        
    @EndDate DATETIME = NULL,   --N'01/15/2014'        
    @IsExport BIT = 0,   
 @CompanyID INT = 0,   
 @CurrentAll BIT = 0        
  ,@CountryID INT = 0        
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
        
  print @StartDate       
  print @EndDate      
        IF @RequirementID = 0          
        BEGIN          
            SET @RequirementID = NULL;          
        END;          
        PRINT @StartDate;          
        PRINT @endDate;          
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
            PRINT '@RequirementID  is null';          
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
        IF (@IsExport = 0)          
        BEGIN          
            IF (@RequirementID IS NULL)          
            BEGIN          
    --            SELECT DISTINCT RM.RequirementID          
    -- ,RM.RequirementCode          
    -- ,CM.ClientName          
    -- ,JTM.JobTitleText          
    -- ,isnull(RR.BillRateFromClient, 0) AS BillRateFromClient          
    -- ,isnull(RR.PayRateToCandidate, 0) AS PayRateToCandidate          
    -- ,RM.PositionsOpened          
    -- ,RM.Slots          
    -- ,isnull(umAMTxn.DisplayUserName, '--') AS AccountManager          
    -- ,isnull(umRCTxn.DisplayUserName, '--') AS ResourceCoordinator          
    -- ,isnull(CCT.ClientContactName, '--') AS ClientContactName          
    -- ,convert(varchar(15), isnull(RD.CreatedDate, getdate()),101) AS CreatedDate          
    -- ,COUNT(DISTINCT RM.RequirementID) OVER () AS TotalCount          
    -- ,(Convert(decimal(9,2),(isnull(RR.BillRateFromClient, 0.00) - isnull(RR.PayRateToCandidate, 0.00)) / Case WHEN CAST(RR. PayRateToCandidate AS decimal(9,2)) = 0.00 Then 1 ELSE isnull(RR.PayRateToCandidate, 1.00) END)) * 100.00  AS MarkUp          
    -- ,(Convert(decimal(9,2),(isnull(RR.BillRateFromClient, 0.00) - isnull(RR.PayRateToCandidate, 0.00)) / Case WHEN CAST(RR.BillRateFromClient AS decimal(9,2)) = 0.00 Then 1 ELSE  isnull(RR.BillRateFromClient, 1.00) END)) * 100.00 AS GrossMargin          
    -- , ActualSubmission=(SELECT count(0)          
    --    FROM Selection  S WITH(NOLOCK)           
    --     INNER JOIN MultipleSelection MS WITH(NOLOCK) ON MS.SelectionID=S.SelectionID           
    --     INNER JOIN SingleSelection SS WITH(NOLOCK) on MS.SelectionId = SS.SelectionID          
    --     INNER JOIN SubmissionTXN sTxn WITH(NOLOCK) ON sTxn.MultipleSelectionID=MS.MultipleSelectionID          
    --     INNER JOIN SubmissionMaster SM WITH(NOLOCK) ON SM.SubmissionID=sTxn.SubmissionID           
    --     WHERE S.RequirementID=RM.RequirementID -- AND SM.SubmissionStatus=2           
    --     AND SS.ActionID Not IN (8,9,10) AND MS.ActionTaken >= 3)          
    -- ,JM.JobTypeText             
    -- ,FillStatus = CASE WHEN RST.StatusID = 8 THEN 1 ELSE 0 END          
    -- ,Recruiter = ISNULL(STUFF(          
    --             (SELECT DISTINCT ',' + umTRTxn.DisplayUserName           
    -- FROM RequirementAssignTxn RAT WITH (NOLOCK)          
    -- INNER JOIN UserMaster umTRTxn WITH (NOLOCK) ON umTRTxn.UserID = RAT.UserID AND umTRTxn.IsActive = 1           
    -- AND umTRTxn.CompanyID = 1 AND umTRTxn.RoleID in(5,4)          
    -- AND RAT.RequirementID = RM.RequirementID          
    --  FOR XML PATH ('')), 1, 1, ''          
    --           ) ,'--')             
    -- ,(          
    --            SELECT ISNULL(DepartmentName, '')          
    --            FROM DepartmentMaster WITH (NOLOCK)          
    --            WHERE DepartmentID = RM.DepartmentID          
    --        ) AS Department          
    -- , COALESCE(ReqLocation.City+', ', '')+COALESCE(ReqLocation.StateShortName+', ', '')+ISNULL(ReqLocation.CountryShortName, '') AS JobLocation,JM.JobTypeID            
    -- --CTM.CityName+', '+STM.StateShortName          
    --FROM #TempReq TT          
    --INNER JOIN RequirementMaster RM WITH (NOLOCK) ON TT.RequirementID = RM.RequirementID          
    --INNER JOIN JobTypeMaster JM WITH(NOLOCK) ON JM.JobTypeID = RM.JobTypeID          
    --INNER JOIN RequirementStatusTxn RST WITH(NOLOCK) ON RST.RequirementID = RM.RequirementID          
    --INNER JOIN ClientMaster CM WITH (NOLOCK) ON CM.ClientID = RM.ClientID              
    --INNER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = RM.JobTitleID          
    --LEFT OUTER JOIN RequirementUserTxn ruTxn WITH (NOLOCK) ON ruTxn .RequirementID = RM.RequirementID          
    --LEFT OUTER JOIN UserMaster umAMTxn WITH (NOLOCK) ON umAMTxn.UserID = ruTxn .AccountManager          
    --LEFT OUTER JOIN UserMaster umRCTxn WITH (NOLOCK) ON umRCTxn.UserID = ruTxn.ResourceCoordinator          
    --LEFT OUTER JOIN RequirementVMSManager RVM WITH (NOLOCK) ON RVM.RequirementID = RM.RequirementID          
    --LEFT OUTER JOIN ClientContactTxn CCT WITH (NOLOCK) ON CCT.ClientContactTxnID = RVM.ClientContactTxnID          
    --LEFT OUTER JOIN RequirementRate RR WITH (NOLOCK) ON RR.RequirementID = RM.RequirementID              
    --LEFT OUTER JOIN RequirementDates RD WITH (NOLOCK) ON Rm.RequirementID = Rd.RequirementID           
    --LEFT OUTER JOIN vw_RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID                
    ----INNER JOIN AddressMaster ADM WITH (NOLOCK) ON ADM.AddressID = ReqLocation.AddressID          
    ----INNER JOIN ZIPCodeMaster ZM WITH (NOLOCK) ON ZM.ZIPCodeID = ADM.ZIPCodeID          
    ----INNER JOIN CityMaster CTM WITH (NOLOCK) ON CTM.CityID = ZM.CityID          
    ----INNER JOIN StateMaster STM WITH (NOLOCK) ON STM.StateID = CTM.StateID          
    --ORDER BY RM.RequirementID          
    --    OFFSET CASE WHEN @PageSize = 0 THEN 0 ELSE @firstRecord END ROWS   FETCH NEXT CASE WHEN @PageSize = 0 THEN 1000000 ELSE @PageSize END ROWS ONLY  
         
    --OPTION (RECOMPILE);          

	;WITH DistinctRequirements AS (
    SELECT 
         RM.RequirementID          
        ,RM.RequirementCode          
        ,CM.ClientName          
        ,JTM.JobTitleText          
        ,ISNULL(RR.BillRateFromClient, 0) AS BillRateFromClient          
        ,ISNULL(RR.PayRateToCandidate, 0) AS PayRateToCandidate          
        ,RM.PositionsOpened          
        ,RM.Slots          
        ,ISNULL(umAMTxn.DisplayUserName, '--') AS AccountManager          
        ,ISNULL(umRCTxn.DisplayUserName, '--') AS ResourceCoordinator          
        ,ISNULL(CCT.ClientContactName, '--') AS ClientContactName          
        ,CONVERT(VARCHAR(15), ISNULL(RD.CreatedDate, GETDATE()), 101) AS CreatedDate          
        ,(CONVERT(DECIMAL(9,2), (ISNULL(RR.BillRateFromClient, 0.00) - ISNULL(RR.PayRateToCandidate, 0.00)) 
            / CASE WHEN CAST(RR.PayRateToCandidate AS DECIMAL(9,2)) = 0.00 THEN 1 ELSE ISNULL(RR.PayRateToCandidate, 1.00) END)) * 100.00 AS MarkUp
        ,(CONVERT(DECIMAL(9,2), (ISNULL(RR.BillRateFromClient, 0.00) - ISNULL(RR.PayRateToCandidate, 0.00)) 
            / CASE WHEN CAST(RR.BillRateFromClient AS DECIMAL(9,2)) = 0.00 THEN 1 ELSE ISNULL(RR.BillRateFromClient, 1.00) END)) * 100.00 AS GrossMargin
        ,ActualSubmission = (
            SELECT COUNT(0)
            FROM Selection S WITH(NOLOCK)
            INNER JOIN MultipleSelection MS WITH(NOLOCK) ON MS.SelectionID = S.SelectionID
            INNER JOIN SingleSelection SS WITH(NOLOCK) ON MS.SelectionId = SS.SelectionID
            INNER JOIN SubmissionTXN sTxn WITH(NOLOCK) ON sTxn.MultipleSelectionID = MS.MultipleSelectionID
            INNER JOIN SubmissionMaster SM WITH(NOLOCK) ON SM.SubmissionID = sTxn.SubmissionID
            WHERE S.RequirementID = RM.RequirementID
            AND SS.ActionID NOT IN (8,9,10)
            AND MS.ActionTaken >= 3
        )
        ,JM.JobTypeText
        ,FillStatus = CASE WHEN RST.StatusID = 8 THEN 1 ELSE 0 END
        ,Recruiter = ISNULL(STUFF((
            SELECT DISTINCT ',' + umTRTxn.DisplayUserName
            FROM RequirementAssignTxn RAT WITH (NOLOCK)
            INNER JOIN UserMaster umTRTxn WITH (NOLOCK) 
                ON umTRTxn.UserID = RAT.UserID 
                AND umTRTxn.IsActive = 1 
                AND umTRTxn.CompanyID = 1 
                AND umTRTxn.RoleID IN (4, 5)
            WHERE RAT.RequirementID = RM.RequirementID
            FOR XML PATH('')
        ), 1, 1, ''), '--')
        ,(SELECT ISNULL(DepartmentName, '') 
          FROM DepartmentMaster WITH (NOLOCK) 
          WHERE DepartmentID = RM.DepartmentID) AS Department
        ,COALESCE(ReqLocation.City + ', ', '') + COALESCE(ReqLocation.StateShortName + ', ', '') + ISNULL(ReqLocation.CountryShortName, '') AS JobLocation
        ,JM.JobTypeID
        ,ROW_NUMBER() OVER (PARTITION BY RM.RequirementID ORDER BY RM.RequirementID) AS rn
    FROM #TempReq TT
    INNER JOIN RequirementMaster RM WITH (NOLOCK) ON TT.RequirementID = RM.RequirementID          
    INNER JOIN JobTypeMaster JM WITH(NOLOCK) ON JM.JobTypeID = RM.JobTypeID          
    INNER JOIN RequirementStatusTxn RST WITH(NOLOCK) ON RST.RequirementID = RM.RequirementID          
    INNER JOIN ClientMaster CM WITH (NOLOCK) ON CM.ClientID = RM.ClientID              
    INNER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = RM.JobTitleID          
    LEFT OUTER JOIN RequirementUserTxn ruTxn WITH (NOLOCK) ON ruTxn.RequirementID = RM.RequirementID          
    LEFT OUTER JOIN UserMaster umAMTxn WITH (NOLOCK) ON umAMTxn.UserID = ruTxn.AccountManager          
    LEFT OUTER JOIN UserMaster umRCTxn WITH (NOLOCK) ON umRCTxn.UserID = ruTxn.ResourceCoordinator          
    LEFT OUTER JOIN RequirementVMSManager RVM WITH (NOLOCK) ON RVM.RequirementID = RM.RequirementID          
    LEFT OUTER JOIN ClientContactTxn CCT WITH (NOLOCK) ON CCT.ClientContactTxnID = RVM.ClientContactTxnID          
    LEFT OUTER JOIN RequirementRate RR WITH (NOLOCK) ON RR.RequirementID = RM.RequirementID              
    LEFT OUTER JOIN RequirementDates RD WITH (NOLOCK) ON Rm.RequirementID = Rd.RequirementID           
    LEFT OUTER JOIN vw_RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID
)
SELECT * , COUNT(RequirementID) OVER () AS TotalCount
FROM DistinctRequirements
WHERE rn = 1
ORDER BY RequirementID
OFFSET CASE WHEN @PageSize = 0 THEN 0 ELSE @firstRecord END ROWS   
FETCH NEXT CASE WHEN @PageSize = 0 THEN 1000000 ELSE @PageSize END ROWS ONLY
OPTION (RECOMPILE);

    END;          
            ELSE          
            BEGIN          
               SELECT S.SelectionID          
     ,TT.RequirementID          
     ,CM.CandidateID               
      ,(          
      SELECT max(ActionTakenDate)          
      FROM MultipleSelection WITH (NOLOCK)          
      WHERE SelectionID = S.SelectionID          
       AND ActionTaken = SS.ActionID          
      ) AS ActionTakenDate          
     ,AM.ActionName          
     ,isnull(CM.FirstName, '') + ' ' + isnull(CM.LastName, '') AS CandidateName          
     ,CM.CandidateCode          
     ,CM.Email          
     ,CASE           
      WHEN MS.ActionTaken = 7          
       THEN OAM.BillRateFromClient          
      ELSE CASE           
        WHEN MS.ActionTaken = 6          
         THEN ORM.BillRateFromClient          
        ELSE CASE           
          WHEN MS.ActionTaken = 2          
           THEN PM.Amount          
          ELSE SM.BillRateFromClient          
          END          
        END          
      END AS BillRateFromClient          
     ,CASE           
      WHEN MS.ActionTaken = 7          
       THEN OAM.PayRateToCandidate          
      ELSE CASE           
        WHEN MS.ActionTaken = 6          
         THEN ORM.PayRateToCandidate          
        ELSE CASE           
          WHEN MS.ActionTaken = 2          
           THEN PM.Amount          
          ELSE SM.BillRateFromClient          
          END          
        END          
      END AS PayRateToCandidate          
     ,PTM.PayRateTypeText as PayRateType          
     ,isnull((          
       SELECT UM.DisplayUserName          
       FROM MultipleSelection MS WITH (NOLOCK)          
       INNER JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID = MS.UserID          
       WHERE SelectionID = S.SelectionID          
        AND ActionTaken = SS.ActionID          
       ), '') AS ActionBy          
    ,CM.Home          
    ,CM.Mobile          
    ,CM.Fax          
    ,CM.Work          
    ,CM.WorkExt          
    ,(Convert(decimal(9,2),(isnull(RR.BillRateFromClient, 0.00) - isnull(RR.PayRateToCandidate, 0.00)) / Case WHEN CAST(RR. PayRateToCandidate AS decimal(9,2)) = 0.00 Then 1.00 ELSE isnull(RR.PayRateToCandidate, 1.00) END)) * 100.00  AS MarkUp          
    ,(Convert(decimal(9,2),(isnull(RR.BillRateFromClient, 0.00) - isnull(RR.PayRateToCandidate, 0.00)) / Case WHEN CAST(RR.BillRateFromClient AS decimal(9,2)) = 0.00 Then 1.00 ELSE  isnull(RR.BillRateFromClient, 1.00) END)) * 100.00 AS GrossMargin,dbo.UDF_CheckCompanyRestriction(3,CM.CandidateID, @UserID, S.RequirementID) as RestrictVisibility          
    FROM #TempReq TT          
    INNER JOIN RequirementMaster rm ON TT.RequirementID = RM.RequirementID          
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
    LEFT OUTER JOIN PayRateTypeMaster PTM WITH (NOLOCK) ON           
     PTM.PayRateTypeID=          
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
    WHERE isnull(SS.ActionID, 0) >= 3           
            END;          
        END;          
        ELSE          
        BEGIN          
            SELECT RM.RequirementCode          
     ,CM.ClientName          
     ,JTM.JobTitleText          
      ,[RequirementAddress] = COALESCE(VRL.City+', ', '')+COALESCE(VRL.StateShortName+', ', '')+ISNULL(VRL.CountryShortName, '')          
     ,isnull(RR.BillRateFromClient, 0.00) AS BillRateFromClient          
     ,isnull(RR.PayRateToCandidate, 0.00) AS PayRateToCandidate          
     ,RM.PositionsOpened          
     ,RM.Slots          
     ,isnull(umAMTxn.DisplayUserName, '--') AS AccountManager          
     ,isnull(umRCTxn.DisplayUserName, '--') AS ResourceCoordinator          
     ,isnull(CCT.ClientContactName, '--') AS ClientContactName          
     ,convert(VARCHAR(15), isnull(RD.CreatedDate, getdate()), 101) AS CreatedDate          
     ,OwnerName = isnull(STUFF((          
        SELECT ',' + UM.DisplayUserName          
        FROM RequirementAssignTxn RAT WITH(NOLOCK)          
        INNER JOIN UserMaster UM ON UM.UserID = RAT.UserID          
        WHERE RAT.RequirementID = RM.RequirementID          
         AND RAT.IsRequirementAssignedActive = 1          
        FOR XML PATH('')          
        ), 1, 1, ''), '')          
     ,(          
     SELECT max(ActionTakenDate)          
     FROM MultipleSelection WITH (NOLOCK)          
     WHERE SelectionID = S.SelectionID          
      AND ActionTaken = SS.ActionID          
     ) AS ConfirmationDate          
    ,AM.ActionName          
    ,isnull(CNM.FirstName, '') + ' ' + isnull(CNM.LastName, '') AS CandidateName          
    ,CNM.CandidateCode          
    ,CM.Email          
    ,CASE           
     WHEN MS.ActionTaken = 7          
      THEN OAM.BillRateFromClient          
     ELSE CASE           
       WHEN MS.ActionTaken = 6          
        THEN ORM.BillRateFromClient          
       ELSE CASE           
         WHEN MS.ActionTaken = 2          
          THEN PM.Amount          
         ELSE SM.BillRateFromClient          
         END          
    END          
     END AS BillRate          
    ,CASE           
     WHEN MS.ActionTaken = 7          
      THEN OAM.PayRateToCandidate          
     ELSE CASE           
       WHEN MS.ActionTaken = 6          
        THEN ORM.PayRateToCandidate          
       ELSE CASE           
         WHEN MS.ActionTaken = 2          
          THEN PM.Amount          
         ELSE SM.BillRateFromClient          
         END          
       END          
     END AS PayRate          
    ,isnull((          
      SELECT UM.DisplayUserName          
      FROM MultipleSelection MS WITH (NOLOCK)          
      INNER JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID = MS.UserID          
      WHERE SelectionID = S.SelectionID          
       AND ActionTaken = SS.ActionID          
      ), '') AS ActionBy          
    ,CNM.Home          
    ,CNM.Mobile          
    ,CNM.Fax          
    ,CNM.Work          
    ,CNM.WorkExt          
    ,(Convert(decimal(9,2),(isnull(RR.BillRateFromClient, 0.00) - isnull(RR.PayRateToCandidate, 0.00)) / Case WHEN CAST(RR. PayRateToCandidate AS decimal(9,2)) = 0.00 Then 1.00 ELSE isnull(RR.PayRateToCandidate, 1.00) END)) * 100.00  AS MarkUp          
    ,(Convert(decimal(9,2),(isnull(RR.BillRateFromClient, 0.00) - isnull(RR.PayRateToCandidate, 0.00)) / Case WHEN CAST(RR.BillRateFromClient AS decimal(9,2)) = 0.00 Then 1.00 ELSE  isnull(RR.BillRateFromClient, 1.00) END)) * 100.00 AS GrossMargin        
  
    
    ,dbo.UDF_CheckCompanyRestriction(3,CNM.CandidateID, @UserID, S.RequirementID) as RestrictVisibility            
    FROM #TempReq TT          
    INNER JOIN RequirementMaster RM WITH (NOLOCK) ON TT.RequirementID = RM.RequirementID          
    LEFT OUTER JOIN RequirementUserTxn rmUserTxn WITH (NOLOCK) ON rmUserTxn .RequirementID = RM.RequirementID          
    LEFT OUTER JOIN UserMaster umAMTxn WITH (NOLOCK) ON umAMTxn.UserID = rmUserTxn.AccountManager          
    LEFT OUTER JOIN UserMaster umRCTxn WITH (NOLOCK) ON umRCTxn.UserID = rmUserTxn.AccountManager          
    LEFT OUTER JOIN RequirementVMSManager RVM WITH (NOLOCK) ON RVM.RequirementID = RM.RequirementID          
    LEFT OUTER JOIN ClientContactTxn CCT WITH (NOLOCK) ON CCT.ClientContactTxnID = RVM.ClientContactTxnID          
    LEFT OUTER JOIN RequirementRate RR WITH (NOLOCK) ON RR.RequirementID = RM.RequirementID          
    LEFT OUTER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = RM.JobTitleID          
    LEFT OUTER JOIN RequirementDates RD WITH (NOLOCK) ON Rm.RequirementID = Rd.RequirementID          
    LEFT OUTER JOIN ClientMaster CM WITH (NOLOCK) ON CM.ClientID = RM.ClientID          
    LEFT OUTER JOIN vw_RequirementLocation AS VRL WITH (NOLOCK) ON VRL.RequirementID = RM.RequirementID            
   -- )          
   --SELECT FF.*          
    --,(          
    -- SELECT max(ActionTakenDate)          
    -- FROM MultipleSelection WITH (NOLOCK)          
    -- WHERE SelectionID = S.SelectionID          
    --  AND ActionTaken = SS.ActionID          
    -- ) AS ActionTakenDate          
    --,AM.ActionName          
    --,isnull(CM.FirstName, '') + ' ' + isnull(CM.LastName, '') AS CandidateName          
    --,CM.Email          
    --,CASE           
    -- WHEN MS.ActionTaken = 7          
  --  THEN OAM.BillRateFromClient          
    -- ELSE CASE           
    --   WHEN MS.ActionTaken = 6          
    --    THEN ORM.BillRateFromClient          
    --   ELSE CASE           
    --     WHEN MS.ActionTaken = 2          
    --      THEN PM.Amount          
    --     ELSE SM.BillRateFromClient          
    --     END          
    --   END          
    -- END AS BillRateFromClient          
    --,CASE           
    -- WHEN MS.ActionTaken = 7          
    --  THEN OAM.PayRateToCandidate          
    -- ELSE CASE           
    --   WHEN MS.ActionTaken = 6          
    --    THEN ORM.PayRateToCandidate          
    --   ELSE CASE           
    --     WHEN MS.ActionTaken = 2          
    --      THEN PM.Amount          
    --     ELSE SM.BillRateFromClient          
    --     END          
    --   END          
    -- END AS PayRateToCandidate          
    --,isnull((          
    --  SELECT UM.DisplayUserName          
    --  FROM MultipleSelection MS WITH (NOLOCK)          
    --  INNER JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID = MS.UserID          
    --  WHERE SelectionID = S.SelectionID          
    --   AND ActionTaken = SS.ActionID          
    --  ), '') AS ActionBy          
   --FROM final FF          
   LEFT OUTER JOIN Selection S WITH (NOLOCK) ON RM.RequirementID = S.RequirementID          
   LEFT OUTER JOIN SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID          
   LEFT OUTER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = S.SelectionID          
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
   LEFT OUTER JOIN CandidateMaster CNM WITH (NOLOCK) ON CNM.CandidateID = S.CandidateID          
   WHERE isnull(SS.ActionID, 0) >= 3;          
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

