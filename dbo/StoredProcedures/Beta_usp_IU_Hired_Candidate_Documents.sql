
CREATE PROCEDURE [dbo].[Beta_usp_IU_Hired_Candidate_Documents]      
-- =============================================      
-- Author  : HARESH KYADA      
-- Create date : 01/30/2019      
-- Description : Insert/update Hired Candidate documents      
-- Parameters : Exec [Beta_usp_IU_Hired_Candidate_Documents]       
-- =================================================     
/*----------------------------------------------------------------------------------------------------      
Update History :-      
----------------------------------------------------------------------------------------------------      
SrNo.   UpdatedDate      UpdatedBy                   Description      
1.  13 Mar 2025      Ravisha      Added parameter @OfferAcceptedTXNID to get value for @EmploymentOATXNID if null or 0    
2.   27-May -2025    chaitali     hardcoded value replace with @OfferAcceptedID parameter to get value of  @OfferAcceptedTXNID,if @EmploymentOATXNID is null or 0   
----------------------------------------------------------------------------------------------------*/    
 @EmploymentOATXNID INT=0      
 ,@ClientID INT=0      
 ,@ContractTypeID INT=0      
 ,@CreatedOrModifiedBy INT=0      
 ,@CompanyID TINYINT=0      
 ,@DocumentATTACH Beta_ClientHiringDocumentAttachmentType READONLY      
 ,@OfferAcceptedID INT = 0    
AS      
BEGIN      
 BEGIN TRY      
       
 SET NOCOUNT ON;      
    
 DECLARE @OfferAcceptedTXNID INT = 0;    
    
 IF ((@EmploymentOATXNID IS NULL OR @EmploymentOATXNID = 0) AND (@OfferAcceptedID <> 0 AND @OfferAcceptedID IS NOT NULL))    
 BEGIN    
 SELECT @OfferAcceptedTXNID = OfferAcceptedTXNID FROM  OfferAcceptedTXN WITH(NOLOCK) WHERE OfferAcceptedID = @OfferAcceptedID   ---9623    
    
 SELECT @EmploymentOATXNID = EmploymentOATXNID    
 FROM dbo.EmploymentOfferAcceptedTXN WITH (NOLOCK)      
    WHERE OfferAcceptedTXNID = @OfferAcceptedTXNID      
 END    
    
 IF (@EmploymentOATXNID<>0)      
  BEGIN      
   INSERT INTO [dbo].ClientHiringDocument(ClientID      
    ,ContractTypeID      
    ,IsDocumentVerified      
    ,HiringDocumentName      
    ,HiringDocument      
    ,HiringDocumentLabel      
    ,DocumentExtension      
    ,DocumentType      
    ,ClientDocumentOnContractID      
    ,EmploymentOATXNID      
    ,CreatedBy      
    ,ModifiedBy      
    ,CompanyID      
    )        
   SELECT @ClientID      
    ,@ContractTypeID      
    ,0      
    ,HiringDocumentName      
    ,HiringDocument      
    ,HiringDocumentLabel      
    ,DocumentExtension      
    ,DocumentType      
    ,NULL      
    ,@EmploymentOATXNID      
    ,@CreatedOrModifiedBy      
    ,@CreatedOrModifiedBy      
    ,@CompanyID      
    FROM  @DocumentATTACH;      
  END      
     SELECT @EmploymentOATXNID      
 END TRY             
 BEGIN CATCH      
  EXEC dbo.uspErrorHandling       
 END CATCH;      
END

GO

