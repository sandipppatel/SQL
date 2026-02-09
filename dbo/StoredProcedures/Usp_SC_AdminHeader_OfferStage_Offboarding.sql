
  
CREATE PROCEDURE [dbo].[Usp_SC_AdminHeader_OfferStage_Offboarding]   
/*
--===========================================================  
-- Author      : Haresh Kyada  
-- Created On  : 01/05/2022  
-- Description : Offboarding count for employer program dashboard  
-- Parameters  : Exec [Usp_SC_AdminHeader_OfferStage_Offboarding] NULL,'01/01/2021','12/31/2021',1,0,0  
--===========================================================  

----------------------------------------------------------------------------------------------------        
 Update History :-        
----------------------------------------------------------------------------------------------------        
| SrNo | UpdatedDate | UpdatedBy     | Description                            |
|------|-------------|---------------|----------------------------------------|
| 1    | 06/06/2025  | Brijesh       | Pfizer dashboard issue resolved        |
| 2    | 06/08/2025  | Haresh Kyada  | Added Pfizer ClientID-based conditional filter logic     |
  Pfizer ClientID Logic:
 1. Retrieve PfizerClientID from AppConfig for CompanyID = 1.
 2. If @ClientID = PfizerClientID, enforce: RM.CompanyID = 14 (Pfizer-specific).
 3. Else (for other clients), allow all (1 = 1).
 4. Ensure RM.ClientID = @ClientID always.
============================================================================================
*/  

--declare  
@LocationID VARCHAR(2000) = NULL,  
@StartDate     DATETIME     = null,--'01/01/2025',    
@EndDate     DATETIME     =  null,--'12/31/2025',    
@ClientID INT= 0,  
@RequirementID INT=0,  
@DepartmentID INT=0,  
@CompanyID INT= 0  
AS  
     BEGIN  
         BEGIN TRY  
             SET NOCOUNT ON;  
             --DECLARE @tmpLocation TABLE(LocationID INT);  
   DECLARE @PfizerID INT=0
			 select @PfizerID=KeyValue FROM AppConfig WITH(NOLOCK) WHERE keytext='PfizerClientID' AND CompanyID=1  


    IF @RequirementID IS NULL  
    BEGIN  
     SET @RequirementID=0  
    END  
  
    IF(@StartDate IS NULL)  
    BEGIN  
     SET @StartDate=GETDATE()  
    END  
   IF(@EndDate IS NULL)  
    BEGIN  
     SET @EndDate=GETDATE()  
    END  
  
   SET @StartDate =DATEADD(D, DATEDIFF(d, 0, @StartDate), 0)       
   SET @EndDate = DATEADD(ms, 86399997, @EndDate);  
              
             IF @CompanyID = 0  
                OR @CompanyID IS NULL  
                 BEGIN  
                     SET @CompanyID = 1;  
                 END;  
       
   
   DECLARE @Hired INT = 0 ,  
    @NotHired INT = 0 ,  
    @AvgIntToOA INT = 0 ,  
    @AvgOAtoHired INT = 0 ,  
    @InProgress INT = 0 ,  
    @Terminated INT = 0,  
    @Contigent INT = 0,  
    @ContractToHire INT = 0,  
    @DirectHire INT = 0,  
    @ConverttoHire INT = 0,  
    @TotalOfferAccepted INT = 0,  
    @TotalDirectHired INT = 0,  
    @TotalHeadCount INT = 0,  
    @TotalConvertToHire INT = 0  
    ,@Onboarding INT= 0,  
    @OfferReceived INT= 0  
    ,@AssignmentCompletedCount INT= 0  
    ,@TotalConcluded INT= 0  
                ,@TerminatedCovid INT= 0  
    ,@ContractorResignation INT= 0  
    ,@Transferred INT= 0  
    ,@activeHeadCount INT= 0  
  
 --offer Received  
    SELECT @OfferReceived = COUNT(0)  
            FROM dbo.Selection AS S WITH (NOLOCK)  
    INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID  
    INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID  
    INNER JOIN DBO.RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID  
    INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = S.CandidateID  
    INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID  
    INNER JOIN OfferReceivedTXN AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID          
    INNER JOIN OfferReceivedMaster AS OAM WITH (NOLOCK) ON OAM.OfferReceivedID = OAT.OfferReceivedID   
     left JOIN vw_SC_AdminHeader_RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID  
  
   WHERE   
   --SS.ActionID = 6  
     Ms.actionTaken = 6   
    AND MS.ActionTakenDate  between @StartDate AND @EndDate  
                AND ((@PfizerID=@ClientID AND RM.CompanyID = 14)OR(@PfizerID<>@ClientID AND 1=1))                             
        and  RM.ClientID = @ClientID   
    AND ((@DepartmentID = 0 AND 1 = 1) OR (@DepartmentID > 0 AND RM.DepartmentID = @DepartmentID))  
                AND ((@RequirementID = 0 AND 1 = 1) OR (@RequirementID > 0 AND RM.RequirementID = @RequirementID))  
    AND RST.StatusID <> 10   
    AND ((@LocationID IS NOT NULL AND ReqLocation.StateID IN    
                                                        (    
                                            SELECT CAST(Data AS INT)    
                                                          FROM dbo.Split(@LocationID, ',')    
                                                        )) OR (@LocationID IS NULL AND 1 = 1))  
  
 -- Onboarding Candidates  
               
   SELECT @Onboarding = COUNT(0)  
            FROM dbo.Selection AS S WITH (NOLOCK)  
    INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID  
    INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID  
    INNER JOIN DBO.RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID  
    INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = S.CandidateID  
    INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID  
    INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID  
    INNER JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID  
    INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = Ms.UserID  
    INNER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID  
    LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID  
    LEFT JOIN Employment E WITH (NOLOCK) ON E.EmploymentOATXNID = EOATXN.EmploymentOATXNID  
    LEFT OUTER JOIN( SELECT EmploymentOATXNID,EmploymentExpectedEndDate AS EEDate,ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID   
     ORDER BY ModifiedDate DESC) destrank  
                FROM EmploymentEnd WITH(NOLOCK)  
    ) enddate ON enddate.EmploymentOATXNID = EOATXN.EmploymentOATXNID  
     AND enddate.destrank = 1  
    left JOIN vw_SC_AdminHeader_RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID  
       
   WHERE Ms.actionTaken = 7  
    AND CAST(Ms.ActionTakenDate AS DATE) BETWEEN CAST(ISNULL(@StartDate, Ms.ActionTakenDate) AS DATE) AND CAST(ISNULL(@EndDate, Ms.ActionTakenDate) AS DATE)  
    --AND ISNULL(E.EmploymentStartDate, oam.OfferAcceptedStartDate)  between @StartDate AND @EndDate  
                AND ((@PfizerID=@ClientID AND RM.CompanyID = 14)OR(@PfizerID<>@ClientID AND 1=1))                             
        and  RM.ClientID = @ClientID   
    AND ((@DepartmentID = 0 AND 1 = 1) OR (@DepartmentID > 0 AND RM.DepartmentID = @DepartmentID))  
                AND ((@RequirementID = 0 AND 1 = 1) OR (@RequirementID > 0 AND RM.RequirementID = @RequirementID))  
    AND RST.StatusID <> 10 AND ((@LocationID IS NOT NULL AND ReqLocation.StateID IN    
                                                        (    
                                            SELECT CAST(Data AS INT)    
                                                          FROM dbo.Split(@LocationID, ',')    
                                                        )) OR (@LocationID IS NULL AND 1 = 1))  
     
 --Datewise Total Converted To Hired Count  
              SELECT @TotalConvertToHire = COUNT(0)  
             FROM dbo.Selection AS S WITH (NOLOCK)  
                  INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID  
                  INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID  
                  INNER JOIN DBO.RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID  
                  INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID  
                  INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID  
                  INNER JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID  
                  INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = Ms.UserID  
                  INNER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID  
                  LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID  
                  LEFT JOIN Employment E WITH (NOLOCK) ON E.EmploymentOATXNID = EOATXN.EmploymentOATXNID  
                  LEFT OUTER JOIN  
             (  
                 SELECT EmploymentOATXNID,  
                        EmploymentExpectedEndDate AS EEDate,  
                        ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate DESC) destrank  
                 FROM EmploymentEnd WITH (NOLOCK)  
             ) enddate ON enddate.EmploymentOATXNID = EOATXN.EmploymentOATXNID  
                          AND enddate.destrank = 1  
                  LEFT OUTER JOIN EmploymentProjectStatusMaster EmS WITH (NOLOCK) ON EmS.EmploymentProjectStatusMasterID = EPSD.EmploymentProjectStatusMasterID  
    left JOIN vw_SC_AdminHeader_RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID  
  
             WHERE SS.ActionID = 7  
                AND EPSD.EmploymentProjectStatusMasterID in  (9,14)  
                AND Ms.actionTaken = 7  
                AND OAM.HiringStatusID = 2  
                AND (ISNULL(ISNULL(enddate.EEDate, E.ModifiedDate), E.CreatedDate) BETWEEN @StartDate AND @EndDate)  
    AND RST.StatusID <> 10  
     AND ((@PfizerID=@ClientID AND RM.CompanyID = 14)OR(@PfizerID<>@ClientID AND 1=1))                             
        and  RM.ClientID = @ClientID    
    AND ((@DepartmentID = 0 AND 1 = 1) OR (@DepartmentID > 0 AND RM.DepartmentID = @DepartmentID))          
    AND ((@RequirementID = 0 AND 1 = 1) OR (@RequirementID > 0 AND RM.RequirementID = @RequirementID))   
    AND ((@LocationID IS NOT NULL AND ReqLocation.StateID IN    
                                                        (    
                                            SELECT CAST(Data AS INT)    
                                                          FROM dbo.Split(@LocationID, ',')    
                                                        )) OR (@LocationID IS NULL AND 1 = 1));  
               
 --Direct Hire  
    SELECT @DirectHire = COUNT(1)  
             FROM dbo.Selection AS S WITH (NOLOCK)  
                  INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID  
                  INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID  
                  INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID  
                  INNER JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID  
                  INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = Ms.UserID  
                  INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = S.RequirementID  
                  INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID  
      INNER JOIN EmploymentOfferAcceptedTXN eOTxn WITH (NOLOCK) ON OAT.OfferAcceptedTXNID = eOTxn.OfferAcceptedTXNID  
      INNER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = eOTxn.EmploymentOATXNID  
      LEFT OUTER JOIN Employment E WITH (NOLOCK) ON eOTxn.EmploymentOATXNID = E.EmploymentOATXNID  
     left JOIN vw_SC_AdminHeader_RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID  
  
     WHERE SS.ActionID = 7  
    AND Ms.actionTaken = 7  
                AND OAM.HiringStatusID = 2  
    AND OAM.ContractTypeID = 7  
                AND EPSD.EmploymentProjectStatusMasterID IN(15)  
                AND CAST(ISNULL(E.EmploymentStartDate, oam.OfferAcceptedStartDate) AS DATE) between @StartDate AND @EndDate  
                 AND ((@PfizerID=@ClientID AND RM.CompanyID = 14)OR(@PfizerID<>@ClientID AND 1=1))                             
        and  RM.ClientID = @ClientID      
    AND ((@DepartmentID = 0 AND 1 = 1) OR (@DepartmentID > 0 AND RM.DepartmentID = @DepartmentID))          
    AND ((@RequirementID = 0 AND 1 = 1) OR (@RequirementID > 0 AND RM.RequirementID = @RequirementID))      
    AND ((@LocationID IS NOT NULL AND ReqLocation.StateID IN    
                                                        (    
                                            SELECT CAST(Data AS INT)    
                                                          FROM dbo.Split(@LocationID, ',')    
                                                        )) OR (@LocationID IS NULL AND 1 = 1))  
     
  -- Contigent = Contingent + Transferrs  
    SELECT @Contigent = COUNT(distinct MS.MultipleSelectionID)  
             FROM dbo.Selection AS S WITH (NOLOCK)  
                  INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID  
                  INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID  
                  INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID  
                  INNER JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID  
                  INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = Ms.UserID  
                  INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = S.RequirementID  
                  INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID  
                   
      INNER JOIN EmploymentOfferAcceptedTXN eOTxn WITH (NOLOCK) ON OAT.OfferAcceptedTXNID = eOTxn.OfferAcceptedTXNID  
      INNER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = eOTxn.EmploymentOATXNID  
      LEFT OUTER JOIN Employment E WITH (NOLOCK) ON eOTxn.EmploymentOATXNID = E.EmploymentOATXNID  
      INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = S.CandidateID  
      LEFT OUTER JOIN  
      (  
       SELECT RM1.RequirementID,  
        RM1.RequirementCode,  
        S.CandidateID,  
        TCT.CreatedDate  
       FROM TransferredCandidateTxn TCT WITH (NOLOCK)  
         INNER JOIN MultipleSelection MS1 WITH (NOLOCK) ON TCT.OldMultipleSelectionID = MS1.MultipleSelectionID  
         INNER JOIN Selection S WITH (NOLOCK) ON MS1.SelectionID = S.SelectionID  
         INNER JOIN RequirementMaster RM1 WITH (NOLOCK) ON S.RequirementID = RM1.RequirementID  
      ) TransferredReqDtl ON TransferredReqDtl.RequirementID = S.RequirementID  
                                    AND TransferredReqDtl.CandidateID = CM.CandidateID  
      LEFT OUTER JOIN  
      (  
       SELECT EmploymentOATXNID,  
        EmploymentExpectedEndDate AS EEDate,  
        ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate DESC) destrank  
       FROM EmploymentEnd WITH (NOLOCK)  
      ) enddate ON enddate.EmploymentOATXNID = EOTxn.EmploymentOATXNID  
          AND enddate.destrank = 1  
    left JOIN vw_SC_AdminHeader_RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID  
  
             WHERE SS.ActionID = 7  
                AND Ms.actionTaken = 7  
                AND OAM.HiringStatusID = 2  
                  AND EPSD.EmploymentProjectStatusMasterID IN(1,17)  
    AND ((EPSD.EmploymentProjectStatusMasterID = 17 AND ISNULL(ISNULL(ISNULL(TransferredReqDtl.CreatedDate, enddate.EEDate), E.ModifiedDate), E.CreatedDate) BETWEEN @StartDate AND @EndDate)  
     OR (CAST(ISNULL(E.EmploymentStartDate, oam.OfferAcceptedStartDate) AS DATE) between @StartDate AND @EndDate))  
                 AND ((@PfizerID=@ClientID AND RM.CompanyID = 14)OR(@PfizerID<>@ClientID AND 1=1))                             
        and  RM.ClientID = @ClientID    
    AND ((@DepartmentID = 0 AND 1 = 1) OR (@DepartmentID > 0 AND RM.DepartmentID = @DepartmentID))          
    AND ((@RequirementID = 0 AND 1 = 1) OR (@RequirementID > 0 AND RM.RequirementID = @RequirementID))  
     AND ((@LocationID IS NOT NULL    
                                                        AND ReqLocation.StateID IN    
                                                        (    
                                            SELECT CAST(Data AS INT)    
                                                          FROM dbo.Split(@LocationID, ',')    
                                                        )) OR (@LocationID IS NULL AND 1 = 1))  
  
  -- ContractToHire  
  SELECT @ContractToHire = COUNT(distinct MS.MultipleSelectionID)  
             FROM dbo.Selection AS S WITH (NOLOCK)  
                  INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID  
                  INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID  
                  INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID  
                  INNER JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID  
                  INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = Ms.UserID  
                  INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = S.RequirementID  
                  INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID  
     left JOIN vw_SC_AdminHeader_RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID  
      INNER JOIN EmploymentOfferAcceptedTXN eOTxn WITH (NOLOCK) ON OAT.OfferAcceptedTXNID = eOTxn.OfferAcceptedTXNID  
      INNER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = eOTxn.EmploymentOATXNID  
      LEFT OUTER JOIN Employment E WITH (NOLOCK) ON eOTxn.EmploymentOATXNID = E.EmploymentOATXNID  
      INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = S.CandidateID  
      LEFT OUTER JOIN  
      (  
       SELECT RM1.RequirementID,  
        RM1.RequirementCode,  
        S.CandidateID,  
        TCT.CreatedDate  
       FROM TransferredCandidateTxn TCT WITH (NOLOCK)  
         INNER JOIN MultipleSelection MS1 WITH (NOLOCK) ON TCT.OldMultipleSelectionID = MS1.MultipleSelectionID  
         INNER JOIN Selection S WITH (NOLOCK) ON MS1.SelectionID = S.SelectionID  
         INNER JOIN RequirementMaster RM1 WITH (NOLOCK) ON S.RequirementID = RM1.RequirementID  
      ) TransferredReqDtl ON TransferredReqDtl.RequirementID = S.RequirementID  
                                    AND TransferredReqDtl.CandidateID = CM.CandidateID  
      LEFT OUTER JOIN  
      (  
       SELECT EmploymentOATXNID,  
        EmploymentExpectedEndDate AS EEDate,  
        ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate DESC) destrank  
       FROM EmploymentEnd WITH (NOLOCK)  
      ) enddate ON enddate.EmploymentOATXNID = EOTxn.EmploymentOATXNID  
          AND enddate.destrank = 1  
             WHERE SS.ActionID = 7  
                AND Ms.actionTaken = 7  
                AND OAM.HiringStatusID = 2  
    AND OAM.ContractTypeID IN (6)  
                AND EPSD.EmploymentProjectStatusMasterID IN(1,17)  
    AND (ISNULL(ISNULL(enddate.EEDate, E.ModifiedDate), E.CreatedDate) BETWEEN @StartDate AND @EndDate)   
                 AND ((@PfizerID=@ClientID AND RM.CompanyID = 14)OR(@PfizerID<>@ClientID AND 1=1))                             
        and  RM.ClientID = @ClientID       
    AND ((@DepartmentID = 0 AND 1 = 1) OR (@DepartmentID > 0 AND RM.DepartmentID = @DepartmentID))          
    AND ((@RequirementID = 0 AND 1 = 1) OR (@RequirementID > 0 AND RM.RequirementID = @RequirementID))  
     AND ((@LocationID IS NOT NULL    
                                                        AND ReqLocation.StateID IN    
                                                        (    
                                            SELECT CAST(Data AS INT)    
                                                          FROM dbo.Split(@LocationID, ',')    
                    )) OR (@LocationID IS NULL AND 1 = 1))  
  
  -- ContractorResignation  
            SELECT @ContractorResignation = COUNT(1)  
             FROM EmploymentOfferAcceptedTXN eOTxn WITH (NOLOCK)  
                  INNER JOIN OfferAcceptedTXN oTxn WITH (NOLOCK) ON oTxn.OfferAcceptedTXNID = eOTxn.OfferAcceptedTXNID  
                  INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.MultipleSelectionID = oTxn.MultipleSelectionID AND MS.ActionTaken = 7  
                  INNER JOIN Selection SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID  
                  INNER JOIN SingleSelection SLS WITH (NOLOCK) ON SLS.SelectionID = SS.SelectionID  
                  INNER JOIN ActionMaster ATM WITH (NOLOCK) ON SLS.ActionID = ATM.ActionID  
                  INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = SS.CandidateID  
                  INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = SS.RequirementID  
                  INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID  
                  INNER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = RM.JobTitleID  
                  INNER JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = oTxn.OfferAcceptedID  
                  INNER JOIN HiringStatusMaster HSM WITH (NOLOCK) ON HSM.HiringStatusID = OAM.HiringStatusID  
                  INNER JOIN ClientMaster CLI WITH (NOLOCK) ON CLI.ClientID = RM.ClientID  
                  LEFT JOIN RequirementVMSManager RVM WITH (NOLOCK) ON RVM.RequirementID = RM.RequirementID  
                  LEFT JOIN ClientContactTxn CCT WITH (NOLOCK) ON CCT.ClientContactTxnID = RVM.ClientContactTxnID  
                  LEFT JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID  
                  LEFT OUTER JOIN UserMaster AM WITH (NOLOCK) ON AM.UserID = RUT.AccountManager  
                  INNER JOIN Employment E WITH (NOLOCK) ON E.EmploymentOATXNID = eOTxn.EmploymentOATXNID  
                  LEFT OUTER JOIN  
      (  
       SELECT EmploymentOATXNID,  
        EmploymentExpectedEndDate AS EEDate,  
        ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate DESC) destrank  
       FROM EmploymentEnd WITH (NOLOCK)  
      ) enddate ON enddate.EmploymentOATXNID = EOTxn.EmploymentOATXNID  
                          AND enddate.destrank = 1  
                  INNER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = eOTxn.EmploymentOATXNID  
                  LEFT OUTER JOIN EmploymentProjectStatusMaster EmS WITH (NOLOCK) ON EmS.EmploymentProjectStatusMasterID = EPSD.EmploymentProjectStatusMasterID  
    left JOIN vw_SC_AdminHeader_RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID  
             WHERE EPSD.EmploymentProjectStatusMasterID IN(6)  
                AND ISNULL(ISNULL(enddate.EEDate, E.ModifiedDate), E.CreatedDate) BETWEEN @StartDate AND @EndDate  
                AND RST.StatusID <> 10  
     AND ((@PfizerID=@ClientID AND RM.CompanyID = 14)OR(@PfizerID<>@ClientID AND 1=1))                             
        and  RM.ClientID = @ClientID     
    AND ((@DepartmentID = 0 AND 1 = 1) OR (@DepartmentID > 0 AND RM.DepartmentID = @DepartmentID))          
    AND ((@RequirementID = 0 AND 1 = 1) OR (@RequirementID > 0 AND RM.RequirementID = @RequirementID))  
     AND ((@LocationID IS NOT NULL    
                                                        AND ReqLocation.StateID IN    
                                                        (    
                                            SELECT CAST(Data AS INT)    
                                                          FROM dbo.Split(@LocationID, ',')    
                                                        )) OR (@LocationID IS NULL AND 1 = 1))  
  -- Terminated  
             SELECT @Terminated = COUNT(1)  
             FROM EmploymentOfferAcceptedTXN eOTxn WITH (NOLOCK)  
                  INNER JOIN OfferAcceptedTXN oTxn WITH (NOLOCK) ON oTxn.OfferAcceptedTXNID = eOTxn.OfferAcceptedTXNID  
                  INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.MultipleSelectionID = oTxn.MultipleSelectionID  
                                                                   AND MS.ActionTaken = 7  
                  INNER JOIN Selection SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID  
                  INNER JOIN SingleSelection SLS WITH (NOLOCK) ON SLS.SelectionID = SS.SelectionID  
                  INNER JOIN ActionMaster ATM WITH (NOLOCK) ON SLS.ActionID = ATM.ActionID  
                  INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = SS.CandidateID  
                  INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = SS.RequirementID  
                  INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID  
                  INNER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = RM.JobTitleID  
                  INNER JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = oTxn.OfferAcceptedID  
                  INNER JOIN HiringStatusMaster HSM WITH (NOLOCK) ON HSM.HiringStatusID = OAM.HiringStatusID  
                  INNER JOIN ClientMaster CLI WITH (NOLOCK) ON CLI.ClientID = RM.ClientID  
                  LEFT JOIN RequirementVMSManager RVM WITH (NOLOCK) ON RVM.RequirementID = RM.RequirementID  
                  LEFT JOIN ClientContactTxn CCT WITH (NOLOCK) ON CCT.ClientContactTxnID = RVM.ClientContactTxnID  
                  LEFT JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID  
                  LEFT OUTER JOIN UserMaster AM WITH (NOLOCK) ON AM.UserID = RUT.AccountManager  
                  INNER JOIN Employment E WITH (NOLOCK) ON E.EmploymentOATXNID = eOTxn.EmploymentOATXNID  
                  LEFT OUTER JOIN  
             (  
                 SELECT EmploymentOATXNID,  
                        EmploymentExpectedEndDate AS EEDate,  
                        ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate DESC) destrank  
                 FROM EmploymentEnd WITH (NOLOCK)  
             ) enddate ON enddate.EmploymentOATXNID = EOTxn.EmploymentOATXNID  
                          AND enddate.destrank = 1  
                  INNER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = eOTxn.EmploymentOATXNID  
                  LEFT OUTER JOIN EmploymentProjectStatusMaster EmS WITH (NOLOCK) ON EmS.EmploymentProjectStatusMasterID = EPSD.EmploymentProjectStatusMasterID  
    left JOIN vw_SC_AdminHeader_RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID  
             WHERE EPSD.EmploymentProjectStatusMasterID IN(8)  
                AND ISNULL(ISNULL(enddate.EEDate, E.ModifiedDate), OAM.OfferAcceptedEndDate) BETWEEN @StartDate AND @EndDate  
                AND RST.StatusID <> 10  
     AND ((@PfizerID=@ClientID AND RM.CompanyID = 14)OR(@PfizerID<>@ClientID AND 1=1))                             
        and  RM.ClientID = @ClientID   
    AND ((@DepartmentID = 0 AND 1 = 1) OR (@DepartmentID > 0 AND RM.DepartmentID = @DepartmentID))          
    AND ((@RequirementID = 0 AND 1 = 1) OR (@RequirementID > 0 AND RM.RequirementID = @RequirementID))  
     AND ((@LocationID IS NOT NULL    
                                                        AND ReqLocation.StateID IN    
                                                        (    
                                            SELECT CAST(Data AS INT)    
                                                          FROM dbo.Split(@LocationID, ',')    
                                                        )) OR (@LocationID IS NULL AND 1 = 1))  
  
   -- AssignmentCompletedCount  
   SELECT @AssignmentCompletedCount = COUNT(SS.SelectionID)  
             FROM EmploymentOfferAcceptedTXN eOTxn WITH (NOLOCK)  
                  INNER JOIN OfferAcceptedTXN oTxn WITH (NOLOCK) ON oTxn.OfferAcceptedTXNID = eOTxn.OfferAcceptedTXNID  
                  INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.MultipleSelectionID = oTxn.MultipleSelectionID  
                                            AND MS.ActionTaken = 7  
                  INNER JOIN Selection SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID  
                  INNER JOIN SingleSelection SLS WITH (NOLOCK) ON SLS.SelectionID = SS.SelectionID  
                  INNER JOIN ActionMaster ATM WITH (NOLOCK) ON SLS.ActionID = ATM.ActionID  
                  INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = SS.CandidateID  
                  INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = SS.RequirementID  
                  INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID  
                  INNER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = RM.JobTitleID  
                  INNER JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = oTxn.OfferAcceptedID  
                  INNER JOIN HiringStatusMaster HSM WITH (NOLOCK) ON HSM.HiringStatusID = OAM.HiringStatusID  
                  INNER JOIN ClientMaster CLI WITH (NOLOCK) ON CLI.ClientID = RM.ClientID  
                  LEFT JOIN RequirementVMSManager RVM WITH (NOLOCK) ON RVM.RequirementID = RM.RequirementID  
                  LEFT JOIN ClientContactTxn CCT WITH (NOLOCK) ON CCT.ClientContactTxnID = RVM.ClientContactTxnID  
                  LEFT JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID  
                  LEFT OUTER JOIN UserMaster AM WITH (NOLOCK) ON AM.UserID = RUT.AccountManager  
                  INNER JOIN Employment E WITH (NOLOCK) ON E.EmploymentOATXNID = eOTxn.EmploymentOATXNID  
                  LEFT OUTER JOIN  
      (  
       SELECT EmploymentOATXNID,  
        EmploymentExpectedEndDate AS EEDate,  
        ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate DESC) destrank  
       FROM EmploymentEnd WITH (NOLOCK)  
      ) enddate ON enddate.EmploymentOATXNID = EOTxn.EmploymentOATXNID  
                          AND enddate.destrank = 1  
                  INNER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = eOTxn.EmploymentOATXNID  
                  LEFT OUTER JOIN EmploymentProjectStatusMaster EmS WITH (NOLOCK) ON EmS.EmploymentProjectStatusMasterID = EPSD.EmploymentProjectStatusMasterID  
     left JOIN vw_SC_AdminHeader_RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID  
             WHERE EPSD.EmploymentProjectStatusMasterID IN(3)  
                AND ISNULL(ISNULL(enddate.EEDate, E.ModifiedDate), E.CreatedDate) BETWEEN @StartDate AND @EndDate  
                 AND ((@PfizerID=@ClientID AND RM.CompanyID = 14)OR(@PfizerID<>@ClientID AND 1=1))                             
        and  RM.ClientID = @ClientID    
    AND ((@DepartmentID = 0 AND 1 = 1) OR (@DepartmentID > 0 AND RM.DepartmentID = @DepartmentID))          
    AND ((@RequirementID = 0 AND 1 = 1) OR (@RequirementID > 0 AND RM.RequirementID = @RequirementID))  
                AND RST.StatusID <> 10  
    AND ((@LocationID IS NOT NULL    
                                                        AND ReqLocation.StateID IN    
                                                        (    
                                            SELECT CAST(Data AS INT)    
                                                          FROM dbo.Split(@LocationID, ',')    
                                                        )) OR (@LocationID IS NULL AND 1 = 1))  
      
 -- @Hired  
   SELECT @Hired = COUNT(0)  
            FROM dbo.Selection AS S WITH (NOLOCK)  
    INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID  
    INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID  
    INNER JOIN DBO.RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID  
    INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID  
    LEFT JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID  
    LEFT JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID  
    INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = Ms.UserID  
    LEFT JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID  
    LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID  
    LEFT JOIN Employment E WITH (NOLOCK) ON E.EmploymentOATXNID = EOATXN.EmploymentOATXNID  
    LEFT OUTER JOIN(SELECT EmploymentOATXNID,EmploymentExpectedEndDate AS EEDate,ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate DESC) destrank  
     FROM EmploymentEnd WIH(NOLOCK)  
     ) enddate ON enddate.EmploymentOATXNID = EOATXN.EmploymentOATXNID  
     AND enddate.destrank = 1  
    left JOIN vw_SC_AdminHeader_RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID  
    LEFT OUTER JOIN( SELECT CandidateID,CreatedDate FROM (  
     SELECT S.CandidateID,TCT.CreatedDate, ROW_NUMBER() OVER (PARTITION BY S.CandidateID ORDER BY TCT.CreatedDate desc) AS ROWNUM   
     FROM TransferredCandidateTxn TCT WITH (NOLOCK)  
                    INNER JOIN MultipleSelection MS1 WITH (NOLOCK) ON TCT.OldMultipleSelectionID = MS1.MultipleSelectionID  
                    INNER JOIN Selection S WITH (NOLOCK) ON MS1.SelectionID = S.SelectionID  
     GROUP BY S.CandidateID,TCT.CreatedDate  
     ) x WHERE ROWNUM = 1  
    ) TransferredReqDtl ON TransferredReqDtl.CandidateID = S.CandidateID  
            WHERE SS.ActionID = 7  
    AND Ms.actionTaken = 7  
    AND OAM.HiringStatusID = 2   
    AND EPSD.EmploymentProjectStatusMasterID IS NOT NULL   
    AND (EPSD.EmploymentProjectStatusMasterID NOT IN(17)   
    AND ISNULL(E.EmploymentStartDate, oam.OfferAcceptedStartDate) BETWEEN @StartDate AND @EndDate        
    OR (EPSD.EmploymentProjectStatusMasterID IN(17)    
    AND ISNULL(TransferredReqDtl.CreatedDate,ISNULL(E.EmploymentStartDate, oam.OfferAcceptedStartDate)) BETWEEN @StartDate AND @EndDate))  
     AND ((@PfizerID=@ClientID AND RM.CompanyID = 14)OR(@PfizerID<>@ClientID AND 1=1))                             
        and  RM.ClientID = @ClientID     
    AND ((@DepartmentID = 0 AND 1 = 1) OR (@DepartmentID > 0 AND RM.DepartmentID = @DepartmentID))          
    AND ((@RequirementID = 0 AND 1 = 1) OR (@RequirementID > 0 AND RM.RequirementID = @RequirementID))  
                AND RST.StatusID <> 10  
    
    AND ((@LocationID IS NOT NULL    
                                                        AND ReqLocation.StateID IN    
                                                        (    
                                            SELECT CAST(Data AS INT)    
                                                          FROM dbo.Split(@LocationID, ',')    
                                                        )) OR (@LocationID IS NULL AND 1 = 1))  
  
    
  
             SELECT @TotalConcluded = COUNT(1)  
             FROM EmploymentOfferAcceptedTXN eOTxn WITH (NOLOCK)  
    INNER JOIN OfferAcceptedTXN oTxn WITH (NOLOCK) ON oTxn.OfferAcceptedTXNID = eOTxn.OfferAcceptedTXNID  
                INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.MultipleSelectionID = oTxn.MultipleSelectionID  
                                                                   AND MS.ActionTaken = 7  
                INNER JOIN Selection SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID  
                INNER JOIN SingleSelection SLS WITH (NOLOCK) ON SLS.SelectionID = SS.SelectionID  
                INNER JOIN ActionMaster ATM WITH (NOLOCK) ON SLS.ActionID = ATM.ActionID  
                INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = SS.CandidateID  
                INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = SS.RequirementID  
                INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID  
                INNER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = RM.JobTitleID  
                INNER JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = oTxn.OfferAcceptedID  
                INNER JOIN HiringStatusMaster HSM WITH (NOLOCK) ON HSM.HiringStatusID = OAM.HiringStatusID  
                INNER JOIN ClientMaster CLI WITH (NOLOCK) ON CLI.ClientID = RM.ClientID  
                LEFT JOIN RequirementVMSManager RVM WITH (NOLOCK) ON RVM.RequirementID = RM.RequirementID  
                LEFT JOIN ClientContactTxn CCT WITH (NOLOCK) ON CCT.ClientContactTxnID = RVM.ClientContactTxnID  
                LEFT JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID  
                LEFT OUTER JOIN UserMaster AM WITH (NOLOCK) ON AM.UserID = RUT.AccountManager  
                INNER JOIN Employment E WITH (NOLOCK) ON E.EmploymentOATXNID = eOTxn.EmploymentOATXNID  
                LEFT OUTER JOIN  
      (  
       SELECT EmploymentOATXNID,  
        EmploymentExpectedEndDate AS EEDate,  
        ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate DESC) destrank  
       FROM EmploymentEnd WITH (NOLOCK)  
      ) enddate ON enddate.EmploymentOATXNID = EOTxn.EmploymentOATXNID  
                          AND enddate.destrank = 1  
                INNER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = eOTxn.EmploymentOATXNID  
                LEFT OUTER JOIN EmploymentProjectStatusMaster EmS WITH (NOLOCK) ON EmS.EmploymentProjectStatusMasterID = EPSD.EmploymentProjectStatusMasterID  
    left JOIN vw_SC_AdminHeader_RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID  
    LEFT OUTER JOIN  
      (  
       SELECT RM1.RequirementID,  
        RM1.RequirementCode,  
        S.CandidateID,  
        TCT.CreatedDate  
       FROM TransferredCandidateTxn TCT WITH (NOLOCK)  
         INNER JOIN MultipleSelection MS1 WITH (NOLOCK) ON TCT.NewMultipleSelectionID = MS1.MultipleSelectionID  
         INNER JOIN Selection S WITH (NOLOCK) ON MS1.SelectionID = S.SelectionID  
         INNER JOIN RequirementMaster RM1 WITH (NOLOCK) ON S.RequirementID = RM1.RequirementID  
      ) TransferredTo ON TransferredTo.CandidateID = SS.CandidateID  
             WHERE EPSD.EmploymentProjectStatusMasterID NOT IN(1, 15, 16, 17)   
    AND ((EPSD.EmploymentProjectStatusMasterID NOT IN(1, 15, 16)       
    AND ISNULL(ISNULL(enddate.EEDate, E.ModifiedDate), E.CreatedDate) BETWEEN @StartDate AND @EndDate) OR   
     (EPSD.EmploymentProjectStatusMasterID IN(17) AND ISNULL(ISNULL(ISNULL(TransferredTo.CreatedDate, enddate.EEDate), E.ModifiedDate), E.CreatedDate) BETWEEN @StartDate AND @EndDate))  
    AND RST.StatusID <> 10  
     AND ((@PfizerID=@ClientID AND RM.CompanyID = 14)OR(@PfizerID<>@ClientID AND 1=1))                             
        and  RM.ClientID = @ClientID             
    AND ((@DepartmentID = 0 AND 1 = 1) OR (@DepartmentID > 0 AND RM.DepartmentID = @DepartmentID))  
    AND ((@RequirementID = 0 AND 1 = 1) OR (@RequirementID > 0 AND RM.RequirementID = @RequirementID))  
               AND ((@LocationID IS NOT NULL    
                                                        AND ReqLocation.StateID IN    
                                                        (    
                                            SELECT CAST(Data AS INT)    
                                                          FROM dbo.Split(@LocationID, ',')    
                                                        )) OR (@LocationID IS NULL AND 1 = 1))  
   
  
    SELECT  @Onboarding AS Onboarding,  
      @OfferReceived as OfferReceived,  
      @Hired AS 'Hired',  
            @NotHired AS NotHired,  
       CASE  
        WHEN @AvgIntToOA > 0  
        THEN @AvgIntToOA  
        ELSE 0  
       END AS AvgInterviewToOfferAccept,  
       CASE  
        WHEN @AvgOAtoHired > 0  
        THEN @AvgOAtoHired  
        ELSE 0  
       END AS AvgOfferAcceptedToHired,  
     @InProgress AS InProgress,  
     @AssignmentCompletedCount AS AssignmentCompletedCount,  
     @TotalConcluded AS TotalConcluded,  
                    @Terminated AS Terminated,  
                    @TerminatedCovid AS TerminatedDueToCovid,  
     @ContractorResignation AS ContractorResignation,  
     @Transferred AS Transferred,  
     @DirectHire AS DirectHire,  
     @Contigent AS Contigent,  
     @ContractToHire AS ContractToHire,  
     @ConverttoHire AS ConverttoHire,  
     @TotalOfferAccepted AS TotalOfferAccepted,  
     @TotalDirectHired AS TotalDirectHire,  
     @TotalConvertToHire AS TotalConvertToHire,  
     @TotalHeadCount AS TotalHeadCount,  
     @activeHeadCount AS ActiveHeadCount,  
     RetentionRate=CASE WHEN @Hired>0 THEN  
       CONVERT(DECIMAL(9,2), CONVERT(DECIMAL(9,2),(@Hired-(@ContractorResignation+@TotalConcluded)))/@Hired*100)  
      ELSE  
       0.0  
      END       
                      
     SET NOCOUNT OFF;  
         END TRY  
         BEGIN CATCH  
             EXEC uspErrorHandling;  
         END CATCH;  
     END;

GO

