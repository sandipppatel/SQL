
  
CREATE PROCEDURE[Usp_SC_Delete_SubmissionResume]  
-- =============================================  
-- Author  : Haresh Kyada  
-- Create date : 13th SEPT 2022  
-- Description : Delete SubmissionResume for individual   
-- Parameters : Exec [Usp_SC_Delete_SubmissionResume] @ResumeID  
-- =============================================  
@ResumeID INT = 0,  
@CandidateID AS INT = 0  
AS  
BEGIN  
 BEGIN TRY  
  SET NOCOUNT ON;  
  
  IF EXISTS (SELECT 1 FROM SubmissionResume WITH(NOLOCK) WHERE ResumeID = @ResumeID)  
   BEGIN  
    UPDATE SubmissionMaster SET ResumeID=NULL WHERE ResumeID=@ResumeID   
    AND SubmissionID IN(select SubmissionID FROM SubmissionTxn st WITH(NOLOCK)  
     INNER JOIN MultipleSelection MS WITH(NOLOCK)  
      ON MS.MultipleSelectionID=st.MultipleSelectionID  
     Inner join Selection S WITH(NOLOCK)  
      ON S.SelectionID=Ms.SelectionID  
     WHERE S.CandidateID=@CandidateID)  
    DELETE from SelectionResumeTxn where  ResumeID = @ResumeID   
    DELETE FROM SubmissionResume WHERE ResumeID = @ResumeID AND CandidateID = @CandidateID     
   END  
  SELECT @ResumeID  
 END TRY  
 BEGIN CATCH  
  EXEC dbo.Usperrorhandling  
  SELECT 0  
 END CATCH;  
END

GO

