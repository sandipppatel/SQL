CREATE PROCEDURE [Beta_usp_GetAll_Candidate_Rating]  
--===============================================  
 --Author  : Haresh Kyada  
 --Created ON. : 09/05/2019  
 --Description : Candidate Additional Info for individual candidate  
 --Parameter : exec [Beta_usp_GetAll_Candidate_Rating] 3  
     
--===============================================  
 @CompanyID TINYINT=0  
 ,@CandidateID INT = 0  
AS  
  
BEGIN  
  BEGIN TRY  
    SET NOCOUNT ON   
 ----Rating  
 SELECT  ctr.CandidateRatingID  
  ,slm.SkillLevelName  
  ,stm.SkillTypeText  
  ,um.DisplayUserName  
  ,CTR.Comment  
  ,CTR.CandidateID  
  ,ctr.CreatedDate  
  ,SubTp.SkillSubTypeText
 FROM CandidateRating ctr WITH (NOLOCK)  
   INNER JOIN SkillLevelMaster slm WITH (NOLOCK) ON slm.SkillLevelID=ctr.SkillLevelID  
   INNER JOIN SkillTypeMaster stm WITH (NOLOCK) ON stm.SkillTypeID=ctr.SkillTypeID  
   INNER JOIN skillsubTypeMaster subTp WITH (NOLOCK) ON subTp.SkillSubTypeID=ctr.SkillSubTypeID  
   INNER JOIN UserMaster um WITH (NOLOCK) ON um.UserID=ctr.UserID  
 WHERE ctr.CandidateID=@CandidateID AND ctr.CompanyID=@CompanyID  
 ORDER BY ctr.CreatedDate DESC  
  END TRY  
  BEGIN CATCH  
    EXEC uspErrorHandling  
  END CATCH;  
END

GO

