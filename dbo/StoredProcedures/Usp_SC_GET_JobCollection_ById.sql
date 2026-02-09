CREATE PROCEDURE [dbo].[Usp_SC_GET_JobCollection_ById]            
---- =============================================            
---- Author:  Suchit Khunt            
---- Create date: 2025-09-13            
---- Description: Get job collection            
---- EXEC Usp_SC_GET_JobCollection_ById 979841,2833054            
---- =============================================          
--/*          
--Change History          
--Srno    Updated date         User            DESC          
--1       02 oct 2025       Sunil Jadhav      Changed the Location logic for other Jobs         
--*/        
@JobCollectionID AS INT=0,      
@CandidateID int=0      
AS            
BEGIN          
BEGIN TRY         
 SET NOCOUNT ON;            
        DECLARE @OnetID INT=0    
   SELECT              
   @OnetID = KeyValue              
  FROM Appconfig WITH(NOLOCK)             
  WHERE KeyText = 'JobType.Onet.Recommendation'              
    
   SELECT             
    TOP 1 JC.JobCollectionID,            
    Client,            
    JC.JobTitle,            
    JC.Source,            
    CASE WHEN OtherJobsUniqueID IS NOT NULL AND JobCollectionSourceID IN (3,5,6)        
         THEN Concat (JC.Location,' ,', JC.ZipCode,' ,','US')        
      WHEN OtherJobsUniqueID IS NOT NULL AND JobCollectionSourceID =4        
      THEN Concat (JC.Location,' ,',(Select Concat (CM.CityName,' ,',SM.StateShortName)         
             FROM CityMaster CM WITH (NOLOCK)         
       INNER JOIN StateMaster SM WITH (NOLOCK) ON Cm.StateID=SM.StateID        
        WHERE CM.CityID =JC.CityID),' ,',JC.ZipCode,' ,','US')        
        ELSE JC.Location        
   END AS [Location],        
    JC.ZipCode,            
    JC.JobDescription,            
    JC.IsActive,            
    PAI,            
    EAI,            
    DAI,            
    LAI,            
    JobScrapedDate as CreatedDate,            
    JC.IsExpired,            
    JVID,            
    JC.ExpirationDate,            
    JobScrapingCompanyID      
 ,IsJobSaved=CASE WHEN CRTASaved.CandidateRequirementActivityTxnID>0 THEN 1 ELSE 0 END      
 ,CRTASaved.CandidateRequirementActivityTxnID              
    ,CRTA.JobActivityDate AS ViewDate    
 ,CASE WHEN Onet.JobActivityTypeID = @OnetID THEN 1 ELSE 0 END  IsOnet 
 ,sTxn.CandidateJobCollectionStatusTxnID  
FROM             
    JobCollection JC WITH(NOLOCK)        
LEFT JOIN CandidateRequirementActivityTxn CRTA WITH (NOLOCK)            
 ON CRTA.JobCollectionID = JC.JobCollectionID         
                AND CRTA.JobActivityTypeID = 4              
                AND CRTA.CandidateID = @CandidateID              
  LEFT JOIN CandidateRequirementActivityTxn CRTASaved WITH (NOLOCK)          
 ON CRTASaved.JobCollectionID = JC.JobCollectionID      
                AND CRTASaved.JobActivityTypeID = 2              
                AND CRTASaved.CandidateID = @CandidateID    
 OUTER APPLY(SELECT TOP 1 JobActivityTypeID from       
                             CandidateRequirementActivityTxn Onet1 WITH (NOLOCK)              
                         Where Onet1.CandidateID = @CandidateID              
                          AND Onet1.JobcollectionID = JC.JobCollectionID    
        AND Onet1.JobActivityTypeID =  @OnetID              
                          AND (Onet1.IsActive = 1 OR Onet1.IsActive IS NULL)         
                     )Onet 
					 
 LEFT JOIN  CandidateJobCollectionTxn CR WITH(NOLOCK)  
   ON CR.JobCollectionID=CR.JobCollectionID   
    AND CR.CandidateID=@CandidateID  
  LEFT JOIN (SELECT CandidateJobCollectionTxnID,MAX(CandidateJobCollectionStatusTxnID) as CandidateJobCollectionStatusTxnID  
   FROM CandidateJobCollectionStatusTxn  WITH(NOLOCK)  
   GROUP BY CandidateJobCollectionTxnID)CurrentStatus  
  ON CurrentStatus.CandidateJobCollectionTxnID=CR.CandidateJobCollectionTxnID  
  LEFT JOIN CandidateJobCollectionStatusTxn sTxn WITH(NOLOCK)  
   ON sTxn.CandidateJobCollectionStatusTxnID=CurrentStatus.CandidateJobCollectionStatusTxnID  
  LEFT JOIN DirectJobStatusMaster DSM WITH(NOLOCK)  
   ON DSM.DirectJobStatusMasterID=sTxn.DirectJobStatusMasterID 
 WHERE JC.JobCollectionID = @JobCollectionID;             
 END TRY                    
 BEGIN CATCH                    
  EXEC uspErrorHandling;                    
 END CATCH;                    
 SET NOCOUNT OFF;                    
END;

GO

