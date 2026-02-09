CREATE PROCEDURE [usp_Revert_IU_CandidateZipCode]
       -- =============================================
       -- Author            : Shailesh
       -- Create date       : 15-06-2017  
       -- Parameters :      Exec [usp_U_CandidateZipCode]  952671,'45050'
       -- =============================================
       @CandidateID INT=0
       ,@ZipCode VARCHAR(100)=null
AS
BEGIN
       BEGIN TRY
              SET NOCOUNT ON;

              DECLARE @ID INT 

              IF(@CandidateID <> 0 and @CandidateID IS NOT NULL)
              BEGIN
					If not exists(select 1 from  Revert_Candidate_ZipCode where CandidateID=@CandidateID)
						begin
							Insert Into Revert_Candidate_ZipCode(CandidateID,ZipCode)
								Values(@CandidateID,@ZipCode)
						end
					else
						begin
							update Revert_Candidate_ZipCode set ZipCode=@ZipCode where CandidateID=@CandidateID
						end

                     END
              --SELECT @ID
       END TRY

       BEGIN CATCH
              EXEC dbo.Usperrorhandling
       END CATCH;
END

GO

