
CREATE PROCEDURE[Usp_SC_SupportProvider_UploadCandidates] 
-- ============================================= 
-- Author		: Shilpa K 
-- Create date	: 12 AUG 2024 
-- Description	: Register Job Seeker -  Quick Apply 
-- Exec Usp_SC_SupportProvider_UploadCandidates 
 
--select * from SupportProviderCandidateAssignTxn 
-- ============================================= 
 @CandidateID INT = 0  
,@SupportProviderID INT = 0 
,@UserID INT = 0 
,@EmployeesTxn TT_SC_GenericTypeTxn READONLY 
   
AS 
BEGIN 
	SET NOCOUNT ON;     
    BEGIN TRY		 
	     								   
						IF @SupportProviderID IS NOT NULL 
						BEGIN						 
						
						INSERT INTO SupportProviderCandidateAssignTxn(CandidateID,SupportProviderID,CreatedBy,UserID) 
						SELECT @CandidateID,@SupportProviderID,@UserID,ID FROM @EmployeesTxn 
						WHERE ID NOT IN(SELECT UserID FROM SupportProviderCandidateAssignTxn
                         WHERE CandidateID=@CandidateID AND SupportProviderID = @SupportProviderID) 
 
						END							 
		SELECT @CandidateID AS CandidateID 
    END TRY 
    BEGIN CATCH 
        EXEC uspErrorHandling; 
    END CATCH; 
    SET NOCOUNT OFF; 
END;

GO

