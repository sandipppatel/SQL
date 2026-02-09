CREATE PROCEDURE [Usp_Revert_Get_Candidate]
       AS
BEGIN
       BEGIN TRY
       SET NOCOUNT ON;
       
       --Select NewCandidateID AS CandidateID From Revert_Mapping_candidateMaster
        select CandidateID from Revert_Candidate_Zipcode where IsupdateZipcode is null and Zipcode <> ''

   
       END TRY       
                BEGIN CATCH
                     EXEC dbo.uspErrorHandling 
       END CATCH;
END

GO

