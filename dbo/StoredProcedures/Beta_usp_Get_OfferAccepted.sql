CREATE PROCEDURE [dbo].[Beta_usp_Get_OfferAccepted]                           
--------------------------------------------------------                          
--Author  : Haresh Kyada                          
--Created On : 12/28/2018                          
--Description : Offer accepetd Get details                          
--Parameters : EXEC  [dbo].[Beta_usp_Get_OfferAccepted] 1,3096,10934032                        
--=====================================================                        
--S.NO  DATE   NAME  DESCRIPTION                        
--1   28/01/2025   Srishti Gaur  CABID:10796                
--2   25/02/2025   Srishti Gaur  Added a column CurrentStage in select       
--3   19/03/2025   Srishti Gaur  Added a column DSDID in select              
------------------------------------------------------------                        
--declare                
@CompanyID TINYINT                      
,@OfferAcceptedID INT                         
,@SelectionID INT                        
AS                          
BEGIN                          
  BEGIN TRY                          
    SET NOCOUNT ON                          
  IF(@OfferAcceptedID <> 0)                              
   BEGIN                     
    ;WITH RankedSRNTs AS (                  
    SELECT                   
        SRNT.SelectionID,                  
        SRNT.BillRateFromClient,                     
        SRNT.PayRateToCandidate,                    
        SRNT.IsDirectorValidation,                      
        SRNT.IsDSDValidation,   
  SRNT.ActionDateTime,  
        ROW_NUMBER() OVER (PARTITION BY SRNT.SelectionID ORDER BY SRNT.NotificationId DESC) AS RowNum                  
    FROM SendRateUpdateEmailNotificationTxn SRNT                  
    WHERE SRNT.SelectionID = @SelectionID                  
)                                
    SELECT OAM.OfferAcceptedID                          
     ,OfferAcceptedStartDate=CONVERT(VARCHAR(12),OAM.OfferAcceptedStartDate,101)                          
     ,OfferAcceptedEndDate=CONVERT(VARCHAR(12),OAM.OfferAcceptedEndDate,101)  
,BillRateFromClient = CASE  
  WHEN RankedSRNTs.ActionDateTime > OAM.ModifiedDate THEN RankedSRNTs.BillRateFromClient  
  WHEN OAM.ModifiedDate > RankedSRNTs.ActionDateTime THEN OAM.BillRateFromClient  
  ELSE COALESCE(RankedSRNTs.BillRateFromClient, OAM.BillRateFromClient)  
END,  
PayRateToCandidate = CASE  
  WHEN RankedSRNTs.ActionDateTime > OAM.ModifiedDate THEN RankedSRNTs.PayRateToCandidate  
  WHEN OAM.ModifiedDate > RankedSRNTs.ActionDateTime THEN OAM.PayRateToCandidate  
  ELSE COALESCE(RankedSRNTs.PayRateToCandidate, OAM.PayRateToCandidate)  
END  
  --,COALESCE(RankedSRNTs.BillRateFromClient , OAM.BillRateFromClient) AS BillRateFromClient,                       
 -- COALESCE(RankedSRNTs.PayRateToCandidate ,  OAM.PayRateToCandidate) AS PayRateToCandidate                    
     --,OAM.BillRateFromClient                          
     --,OAM.PayRateToCandidate                          
     ,OAM.ActualBillRate                          
     ,OAM.PayRateTypeID                          
     ,OAPD.PerDiemAmount                          
     ,OAM.HiringStatusID                          
     ,OAM.ContractTypeID                               
     ,OAM.Comment                          
     ,OAT.OfferAcceptedTXNID                          
     ,UserID=OAM.ModifiedBy                          
     ,IsFirstTimeHire=OAM.HiringStatusID                          
     ,EOAT.EmploymentOATXNID                               
     ,S.SelectionID                          
     ,S.CandidateID                          
     ,S.RequirementID                          
     ,RM.ClientID                          
     ,CLM.ClientName                          
     ,ClientDivisionID = ISNULL((Select Top 1 ClientDivisionID From UserClientChecks Where OfferAcceptedID = @OfferAcceptedID And ClientDivisionID IS NOT NULL),0)                          
     ,CLM.ClientAccountTypeID                          
     ,IsFirstTimeInProgressMail=0                          
     ,ReasonForNotHiredID                          
     ,JT.JobTypeID                          
     ,JT.JobTypeText as JobTypeName  -- Inserted by kruti                           
     ,IsCCTTraining=CASE WHEN RM.ClientID <> 191 THEN CAST (ISNULL(IsCCTTraining,0) as INT)                          
     ELSE CAST(IsCCTTraining as int) END                          
     ,PendingDocument=STUFF(                          
      (SELECT  '-**-' + vcd.DocumentName                          
        FROM vw_ConsultantPendingDocument  vcd                           
        WHERE vcd.ContractTypeID=OAM.ContractTypeID                          
        AND vcd.ClientID=RM.ClientID                          
        AND vcd.ClientDocumentOnContractID NOT IN                          
        (SELECT ISNULL(ClientDocumentOnContractID,0)                           
        FROM ClientHiringDocument CHM WITH(NOLOCK)                          
         WHERE chm.EmploymentOATXNID=EOAT.EmploymentOATXNID                          
     )                           
       FOR XML PATH ('')), 1, 0, '')                          
     ,IsOnBoardingChecklistExist=(                          
      SELECT Count(0) FROM OnboardingCheckListClientMappingTxn WITH(NOLOCK)                          
      WHERE ClientID=RM.ClientID AND DepartmentID=RM.DepartmentID AND ZipCodeID=AM.ZIPCodeID                                
      )                          
     ,oacTxn.IsDocumentComplete                          
     ,oacTxn.IsCriminalComplete                          
     ,oacTxn.IsDrugTestComplete                          
     ,oacTxn.IsEmploymentComplete                          
     ,oacTxn.IsEducationComplete                         
   ,RankedSRNTs.IsDirectorValidation                   
   ,RankedSRNTs.IsDSDValidation                   
     ,ClientComments=(SELECT top 1 ClientComments                          
                               FROM OfferAcceptedClientCommentTxn oct WITH(NOLOCK)                           
       WHERE Oct.OfferAcceptedID = Oam.OfferAcceptedID                           
        ORDER BY oct.CreatedDate DESC),                          
        AM.ZipcodeID                          
     ,IsOnBoardingCommonChecklistExist=(                          
      SELECT Count(0) FROM OnboardingCommonChecklistMappingTxn WITH(NOLOCK)                          
      WHERE ClientID=RM.ClientID                                
      )                          
      ,case when OAM.Commission!=0 then  isnull(OAM.Commission,rate.Commission) else rate.Commission end as Commission -- added by kruti                  
   ,ss.actionid as CurrentStage       
     ,RUT.DSDID as DSDID      
    FROM [dbo].OfferAcceptedMaster OAM WITH (NOLOCK)                          
     LEFT OUTER JOIN [dbo].OfferAcceptedTXN OAT WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID                          
     LEFT OUTER JOIN [dbo].EmploymentOfferAcceptedTXN EOAT WITH (NOLOCK) ON OAT.OfferAcceptedTXNID = EOAT.OfferAcceptedTXNID                          
     LEFT OUTER JOIN [dbo].OfferAcceptedPerDiem OAPD WITH (NOLOCK) ON OAPD.OfferAcceptedID = OAM.OfferAcceptedID                          
     LEFT OUTER JOIN [dbo].OfferAcceptedContractTXN OACC WITH (NOLOCK) ON OAM.OfferAcceptedID = OACC.OfferAcceptedID                          
     LEFT OUTER JOIN [dbo].MultipleSelection MS WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID                          
     INNER JOIN [dbo].Selection S WITH (NOLOCK) ON MS.SelectionID = S.SelectionID                   
  INNER JOIN [dbo].SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID                            
     INNER JOIN [dbo].CandidateMaster CM WITH (NOLOCK) ON S.CandidateID = CM.CandidateID                          
     INNER JOIN [dbo].RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID                          
     LEFT OUTER JOIN RequirementRate rate WITH (NOLOCK) ON rate.RequirementID = rm.RequirementID                          
     LEFT JOIN RequirementLocation RL WITH(NOLOCK) ON RL.RequirementID=RM.RequirementID                          
     LEFT JOIN AddressMaster AM WITH(NOLOCK) ON AM.AddressID=RL.AddressID                          
     INNER JOIN ClientMaster CLM  WITH (NOLOCK) ON CLM.ClientID = RM.ClientID                           
     LEFT JOIN JobTypeMaster JT WITH(NOLOCK) ON RM.JobTypeID=JT.JobTypeID                          
     LEFT JOIN OfferAcceptedClientUpdateTxn oacTxn WITH (NOLOCK) ON oacTxn.OfferAcceptedID=OAM.OfferAcceptedID                            
  LEFT JOIN RankedSRNTs ON RankedSRNTs.SelectionID = S.SelectionID AND RankedSRNTs.RowNum = 1           
  LEFT JOIN RequirementUserTxn RUT on RUT.RequirementID = RM.RequirementID      
    WHERE OAM.OfferAcceptedID = @OfferAcceptedID                          
     AND OAM.CompanyID=@CompanyID                          
                          
    SELECT OAC.Comments                          
     ,CommentedBy=UM.DisplayUserName                           
     ,OAC.CreatedDate                           
    FROM OfferAcceptedCommentTxn OAC WITH(NOLOCK)                           
    INNER JOIN UserMaster UM WITH(NOLOCK)                          
     ON UM.UserID=OAC.CreatedBy                          
    WHERE OAC.OfferAcceptedID=@OfferAcceptedID AND OAC.CompanyID=@CompanyID                          
    ORDER BY OAC.CreatedDate DESC                               
   END                          
  ELSE                           
   BEGIN                     
   ;WITH RankedSRNTs AS (                  
    SELECT                   
        SRNT.SelectionID,                  
        SRNT.BillRateFromClient,                     
SRNT.PayRateToCandidate,                    
        SRNT.IsDirectorValidation,                      
        SRNT.IsDSDValidation,                  
        ROW_NUMBER() OVER (PARTITION BY SRNT.SelectionID ORDER BY SRNT.NotificationId DESC) AS RowNum                  
    FROM SendRateUpdateEmailNotificationTxn SRNT                  
    WHERE SRNT.SelectionID = @SelectionID                  
)                                
    SELECT                           
     S.SelectionID                          
     ,S.CandidateID                          
     ,S.RequirementID                          
     ,RM.ClientID                          
   ,IsFirstTimeHire=0                          
     ,IsFirstTimeInProgressMail=1                          
     ,OfferAcceptedStartDate=CONVERT(VARCHAR(12),ORI.OfferReceivedStartDate,101)                          
     ,OfferAcceptedEndDate=CONVERT(VARCHAR(12),ORI.OfferReceivedEndDate,101)                          
     --,BillRateFromClient=ISNULL(ORI.BillRateFromClient,SMST.BillRateFromClient)                    
     --,PayRateToCandidate=ISNULL(ORI.PayRateToCandidate,SMST.PayRateToCandidate)                      
  ,BillRateFromClient=COALESCE(RankedSRNTs.BillRateFromClient, ORI.BillRateFromClient, SMST.BillRateFromClient)                   
  ,PayRateToCandidate=COALESCE(RankedSRNTs.PayRateToCandidate, ORI.PayRateToCandidate, SMST.PayRateToCandidate)                     
     ,PayRateTypeID=ISNULL(ORI.PayRateTypeID,SMST.PayRateTypeID)                          
     ,CLM.ClientAccountTypeID                          
     ,JT.JobTypeID                          
     ,JT.JobTypeText as JobTypeName -- inserted by Kruti                           
     ,IsOnBoardingChecklistExist=(                          
     SELECT Count(0) FROM OnboardingCheckListClientMappingTxn WITH(NOLOCK)                          
     WHERE ClientID=RM.ClientID AND DepartmentID=RM.DepartmentID AND ZipCodeID=AM.ZIPCodeID                                
     ),                          
     IsOnBoardingCommonChecklistExist=(                          
      SELECT Count(0) FROM OnboardingCommonChecklistMappingTxn WITH(NOLOCK)                          
      WHERE ClientID=RM.ClientID                                
      )             
     ,RankedSRNTs.IsDirectorValidation                  
  ,RankedSRNTs.IsDSDValidation                  
  ,ss.actionid as CurrentStage      
  ,RUT.DSDID as DSDID      
     FROM [dbo].Selection S WITH (NOLOCK)                           
     --requirement details                          
     INNER JOIN RequirementMaster  RM WITH (NOLOCK) ON RM.RequirementID=S.RequirementID                          
     LEFT JOIN RequirementLocation RL WITH(NOLOCK) ON RL.RequirementID=RM.RequirementID                          
     LEFT JOIN AddressMaster AM WITH(NOLOCK) ON AM.AddressID=RL.AddressID                          
     INNER JOIN ClientMaster CLM WITH (NOLOCK) ON CLM.ClientID = RM.ClientID                          
     --Offere Received Details                          
     LEFT JOIN MultipleSelection OfferReceivedMS WITH (NOLOCK) ON OfferReceivedMS.SelectionID = S.SelectionID AND OfferReceivedMS.ActionTaken=6                          
     LEFT JOIN OfferReceivedTXN ORMTxn WITH (NOLOCK) ON ORMTxn.MultipleSelectionID = OfferReceivedMS.MultipleSelectionID                          
     LEFT JOIN OfferReceivedMaster ORM WITH (NOLOCK) ON ORM.OfferReceivedID = ORMTxn.OfferReceivedID                          
     LEFT JOIN  OfferReceivedInformation ORI WITH (NOLOCK) ON ORI.OfferReceivedID = ORMTxn.OfferReceivedID                          
     LEFT JOIN [dbo].SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID                            
     --submission Details                          
     LEFT JOIN MultipleSelection SubMS WITH (NOLOCK) ON SubMS .SelectionID = S.SelectionID AND SubMS.ActionTaken=3                          
     LEFT OUTER JOIN [dbo].SubmissionTXN STXN WITH (NOLOCK) ON STXN.MultipleSelectionID = SubMS.MultipleSelectionID                          
 LEFT OUTER JOIN [dbo].SubmissionMaster SMST WITH (NOLOCK) ON SMST.SubmissionID = STXN.SubmissionID                          
     LEFT JOIN JobTypeMaster JT WITH(NOLOCK) ON RM.JobTypeID=JT.JobTypeID                          
    LEFT JOIN RankedSRNTs ON RankedSRNTs.SelectionID = S.SelectionID AND RankedSRNTs.RowNum = 1        
   LEFT JOIN RequirementUserTxn RUT on RUT.RequirementID = RM.RequirementID      
     WHERE S.SelectionID= @SelectionID                           
      AND S.CompanyID=@CompanyID                          
   END                          
                          
  EXEC Beta_usp_GetRateUpdateNotificationDetails @SelectionID ;                        
                        
 SET NOCOUNT OFF                          
 END TRY                          
 BEGIN CATCH                          
  EXEC uspErrorHandling                          
 END CATCH;              
END

GO

