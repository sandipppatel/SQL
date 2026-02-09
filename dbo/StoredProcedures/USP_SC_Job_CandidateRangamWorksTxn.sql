CREATE PROCEDURE [dbo].[USP_SC_Job_CandidateRangamWorksTxn]             
/*            
 Author  : Sandip Patel 
 Created date: 19-Jan-2026
 Description : Rangamworks Candiate should be inserted into the CandidateRangamWorksTxn table if it is not existed.
                 
 Parameters : EXEC [dbo].[USP_SC_Job_CandidateRangamWorksTxn]                     
     
            
Update History :-            
------------------------------------------------------------------------------------------------            
SrNo.                        UpdatedDate                  UpdatedBy                     Description            
  
DECLARE 
*/  
AS
BEGIN
    BEGIN TRY

        INSERT INTO CandidateRangamWorksTxn(CandidateID, CompanyID, CreatedDate)
        Select CM.CandidateID, CM.CompanyID, CM.CreatedDate  from CandidateMaster CM WITH(NOLOCK)
	        LEFT JOIN CandidateRangamWorksTxn CR  WITH(NOLOCK) ON Cm.CandidateID = CR.CandidateID
        Where LinkID IS NOT NULL 
        AND CR.CandidateID IS  NULL

    END TRY 
    BEGIN CATCH 
        EXEC uspErrorHandling;
    END CATCH

END

GO

