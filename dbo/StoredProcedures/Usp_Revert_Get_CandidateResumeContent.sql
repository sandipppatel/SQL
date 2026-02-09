
-- =============================================
-- Author:           Shailesh
-- Create date: 06-12-2015

-- =============================================
CREATE PROCEDURE [Usp_Revert_Get_CandidateResumeContent]

       @CandidateID INT =0  

AS
BEGIN
       BEGIN TRY
       SET NOCOUNT ON;      
       

       Select ResumeContent from CandidateResume Where CandidateID = @CandidateID
                     

              
       END TRY       
                BEGIN CATCH
                     EXEC dbo.uspErrorHandling 
       END CATCH;
END

GO

