
CREATE PROCEDURE [dbo].[Beta_usp_Get_OfferReceived]                 
--Author  : Haresh                
--Created On : 12/26/2018                
--Description : Offere Received details...............                
--Parameters : EXEC  [dbo].[Beta_usp_Get_OfferReceived] @OfferReceivedID=1,@SelectionID=1,@CompanyID=1                
-- Updated ON 22/7/2020 - Sweta Rana                
--Added Join to Jobtype Master for bill rate pay rate replace by salary when jobtype is permanent               
 ------------------------------------------------            
 --S.NO   Date   Name   Description             
 --1   08/01/2025   Srishti Gaur CABID:11049   
 --2   25/02/2025 Srishti Gaur Added a column CurrentStage in select  
 --------------------------------------------------            
 --declare            
@CompanyID TINYINT=1              
,@OfferReceivedID INT = 0              
,@SelectionID INT=0             
AS                
BEGIN                
  BEGIN TRY                
    SET NOCOUNT ON                
                
  IF(@OfferReceivedID <> 0)                
   BEGIN                
    SELECT ORM.OfferReceivedID,                
      ORM.IsOfferReceived,                
      ORM.OfferReceivedComment,                      
      OfferReceivedStartDate=CONVERT(VARCHAR(12),ORI.OfferReceivedStartDate,101),                
      OfferReceivedEndDate=CONVERT(VARCHAR(12),ORI.OfferReceivedEndDate,101),                 
      ORI.BillRateFromClient,                
      ORI.PayRateToCandidate,                
      ORI.PayRateTypeID,                
      ORM.IsOfferReceived,                
      S.CandidateID,                
      S.RequirementID,                
      S.SelectionID,                
      JT.JobTypeID,              
   CP.PortalNameID as PortalNameID,              
   P.PortalNameText as PortalName,              
   UENT.IsAMValidation,                
   UENT.IsSDMValidation            
   --UENT.PayRateToCandidate,            
   --UENT.BillRateFromClient            
    ,SS.ActionID as CurrentStage            
    FROM [dbo].OfferReceivedMaster ORM WITH (NOLOCK)                 
     INNER JOIN OfferReceivedTXN oTxn WITH (NOLOCK)  ON oTxn.OfferReceivedID=ORM.OfferReceivedID                
     INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.MultipleSelectionID= oTxn.MultipleSelectionID                
     INNER JOIN Selection S WITH (NOLOCK) ON S.SelectionID= MS.SelectionID                
     INNER JOIN SingleSelection SS WITH (NOLOCK) ON SS.SelectionID= S.SelectionID                
     LEFT JOIN [dbo].OfferReceivedInformation ORI WITH (NOLOCK) ON ORM.OfferReceivedID = ORI.OfferReceivedID                
     LEFT JOIN [dbo].PayRateTypeMaster PRTM WITH (NOLOCK) ON PRTM.PayRateTypeID = ORI.PayRateTypeID                
     LEFT JOIN RequirementMaster RM WITH(NOLOCK) ON S.RequirementID=RM.RequirementID                
     LEFT JOIN JobTypeMaster JT WITH(NOLOCK) ON RM.JobTypeID=JT.JobTypeID                
   LEFT JOIN CandidatePortal CP WITH(NOLOCK) ON CP.CandidateID = S.CandidateID   
      LEFT JOIN PortalNameMaster P WITH(NOLOCK) ON CP.PortalNameID = P.PortalNameID     
    LEFT JOIN (SELECT FilteredBUPRT.SelectionId,FilteredBUPRT.IsAMValidation,FilteredBUPRT.IsSDMValidation , FilteredBUPRT.PayRateToCandidate , FilteredBUPRT.BillRateFromClient            
                FROM (               
             SELECT                
            SelectionId,                
            IsAMValidation,                
            IsSDMValidation,            
   PayRateToCandidate,            
   BillRateFromClient,            
            ROW_NUMBER() OVER (PARTITION BY SelectionId ORDER BY NotificationID DESC) AS RowNum               
        FROM UserEmailNotificationHistorytxn WITH (NOLOCK)               
    ) AS FilteredBUPRT               
    WHERE RowNum = 1               
) UENT ON S.SelectionId = UENT.SelectionId  --CABID:11049            
              
    WHERE ORM.OfferReceivedID = @OfferReceivedID AND ORM.CompanyID=@CompanyID                
   END                 
  ELSE IF(@SelectionID<>0)    
   BEGIN                
    SELECT               
    --SM.BillRateFromClient,                
    --SM.PayRateToCandidate,            
 CASE WHEN UENT.IsAMValidation IS NULL AND UENT.IsSDMValidation IS NULL THEN SM.BillRateFromClient                       
      ELSE UENT.BillRateFromClient                    
      END AS BillRateFromClient,                 
 CASE WHEN UENT.IsAMValidation IS NULL AND UENT.IsSDMValidation IS NULL THEN SM.PayRateToCandidate                
      ELSE UENT.PayRateToCandidate                   
      END AS PayRateToCandidate,            
     SM.PayRateTypeID,                
     S.RequirementID,                
     S.CandidateID,                
     S.SelectionID,                
     JT.JobTypeID ,              
  CP.PortalNameID as PortalNameID,              
  P.PortalNameText as PortalName,              
   UENT.IsAMValidation,              
   UENT.IsSDMValidation            
   --UENT.PayRateToCandidate,            
   --UENT.BillRateFromClient            
     ,SS.ActionID as CurrentStage         
     FROM [dbo].Selection S WITH (NOLOCK)                
     INNER JOIN SingleSelection SS WITH (NOLOCK) ON SS.SelectionID= S.SelectionID                
     INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID= S.SelectionID                     
     INNER JOIN SubmissionTXN sTxn WITH (NOLOCK) ON sTxn.MultipleSelectionID= MS.MultipleSelectionID                
     INNER JOIN SubmissionMaster  SM WITH (NOLOCK) ON SM.SubmissionID=sTxn.SubmissionID                
     INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID=S.RequirementID                
     LEFT JOIN RequirementRate RRATE WITH (NOLOCK) ON RRATE.RequirementID=RM.RequirementID                
     LEFT JOIN JobTypeMaster JT WITH (NOLOCK) ON RM.JobTypeID=JT.JobTypeID                
  LEFT JOIN CandidatePortal CP WITH(NOLOCK) ON CP.CandidateID = S.CandidateID     
    LEFT JOIN PortalNameMaster P WITH(NOLOCK) ON CP.PortalNameID = P.PortalNameID     
              LEFT JOIN (SELECT FilteredBUPRT.SelectionId,FilteredBUPRT.IsAMValidation,FilteredBUPRT.IsSDMValidation , FilteredBUPRT.PayRateToCandidate , FilteredBUPRT.BillRateFromClient            
                FROM (               
             SELECT                
            SelectionId,                
            IsAMValidation,                
            IsSDMValidation,            
   PayRateToCandidate,            
   BillRateFromClient,            
            ROW_NUMBER() OVER (PARTITION BY SelectionId ORDER BY NotificationID DESC) AS RowNum               
        FROM UserEmailNotificationHistorytxn WITH (NOLOCK)               
    ) AS FilteredBUPRT               
    WHERE RowNum = 1               
) UENT ON S.SelectionId = UENT.SelectionId  --CABID:11049            
              
              
    WHERE S.SelectionID= @SelectionID                
     AND S.CompanyID=@CompanyID                
   END                
              
    EXEC Beta_usp_Get_DetailsOfApprovedRatesandSourceBySDM            
 @CompanyID = @CompanyID,                        
 @OfferReceivedID = @OfferReceivedID,                   
 @SelectionID = @SelectionID;              
                   
  SET NOCOUNT OFF                
 END TRY                
 BEGIN CATCH                
  EXEC uspErrorHandling                
 END CATCH;                
END

GO

