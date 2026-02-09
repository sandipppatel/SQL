CREATE PROCEDURE [usp_Get_CandidateRating] 
/*
Author		:	Nikita
Created ON.	:	08/10/2015
Description :	Rating for individual candidate
Parameter	:	exec [usp_Get_CandidateRating] @CandidateRatingID= 7
				exec [usp_Get_CandidateRating] @CandidateID= 120932
   
*/
 @CandidateID INT = 0
 ,@CandidateRatingID int=0
AS

BEGIN
  BEGIN TRY
    SET NOCOUNT ON
	IF(@CandidateID<>0)
	BEGIN
		select  ctr.CandidateRatingID
				,slm.SkillLevelName
				,stm.SkillTypeText
				,um.DisplayUserName
				,CTR.Comment
				,CTR.CandidateID
				,ctr.CreatedDate
			from CandidateRating ctr with (nolock)
			inner join SkillLevelMaster slm with (nolock) on slm.SkillLevelID=ctr.SkillLevelID
			inner join SkillTypeMaster stm with (nolock) on stm.SkillTypeID=ctr.SkillTypeID
			inner join UserMaster um with (nolock) on um.UserID=ctr.UserID
		where ctr.CandidateID=@CandidateID 
	END				
	IF(@CandidateRatingID<>0)
	BEGIN
		 Select ctr.CandidateRatingID
				,ctr.CandidateID
				,ctr.SkillTypeID
				,ctr.SkillLevelID
				,ctr.Comment
				,ctr.UserID
				,ctr.CreatedDate
		from CandidateRating ctr
			WHERE ctr.CandidateRatingID=@CandidateRatingID
	END	
  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO

