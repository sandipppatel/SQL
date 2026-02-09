CREATE PROCEDURE [Beta_usp_GetAll_RequirementBelongItems]     
--====================================================    
 --Author  :Kruti Tur    
 --Created ON. :03/27/2024      
 -- Parameters : [Beta_usp_GetAll_RequirementBelongItems] 1    
--====================================================    
@RequirementID INT=0    
    
AS    
    
BEGIN    
  BEGIN TRY    
    SET NOCOUNT ON    
  --SET -1 FROM ACKNOLODGE CANDIDATE UPDATE REFERENCE BASED ON REQUEST      
  SELECT       
   RequirementBelongItemTxnID    
   --, Isnull(OfferAcceptedID,0) as OfferAcceptedID    
   ,0 as CandidateID    
   ,RequirementID    
   ,KeyText    
   ,isnull(KeyValue,'') as KeyValue    
   ,CreatedBy    
   ,CreatedDate    
   ,CompanyID     
   CompanyID    
  FROM RequirementBelongItemTxn  cref WITH (NOLOCK)       
  WHERE cref.RequirementID=@RequirementID     
  END TRY    
  BEGIN CATCH    
    EXEC uspErrorHandling    
  END CATCH;    
END

GO

