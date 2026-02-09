
CREATE PROCEDURE [USP_AI_IU_SenseToVecRecommendation] 
--===========================================================
-- Author		: Sunil Jadhav
-- Create date	: 08 June 2022
-- Description	: Insert RequiremnetSkills 
-- Parameters	: Exec[dbo].[USP_AI_IU_SenseToVecRecommendation] 
--============================================================
--DECLARE
 @RequirementID   INT            = 0,
 @SkillSearched   VARCHAR(MAX)    =NULL,
 @SearchResultID  VARCHAR(MAX)    =NULL,
 @SkillChosedID   VARCHAR(MAX)    =NULL,
 @UserID          INT            = 0
 AS
     BEGIN     
         BEGIN TRY
		          SET NOCOUNT ON
				 -- --If EXISTS (select 1 from dbo.RequirementSkills where RequirementID=@RequirementID AND UserID=@UserID )
			  --  IF(select count(*)from dbo.SkillRecommendation where RequirementID=@RequirementID AND UserID=@UserID )>0
				 -- BEGIN 
				 --         UPDATE dbo.SkillRecommendation
				 --         SET --SkillSearched = @SkillSearched,
				 --             SearchResultID =@SearchResultID,
				 -- 	        SkillChosedID = @SkillChosedID,
				 --             FlagID=1 ,
					--		  ModifiedBy =@UserID, ModifiedDate = GETDATE()  WHERE RequirementID=@RequirementID AND UserID=@UserID
				 --END
				 -- ELSE 
				    BEGIN
                           INSERT INTO dbo.[SenseToVecRecommendation]
                                  (                           
                                  RequirementID ,                 
                                  SkillSearched ,
                                  SearchResultID ,
		  	                	  SkillChosedID ,
								  UserID,
								  FlagID,
								  CreatedDate,
								  ModifiedBy ,
								  ModifiedDate
								 )
		                   VALUES
                                  ( 
                                  @RequirementID ,                 
                                  @SkillSearched ,
                                  @SearchResultID,
		  	                	  @SkillChosedID ,
								  @UserID ,
								  0,
								  GETDATE(),
								  NULL,
								  NULL
								 )
		      END      
			  SELECT SenseToVecRecommendationID as  SkillRecommendationID FROM dbo.[SenseToVecRecommendation] WITH(NOLOCK) WHERE RequirementID =@RequirementID AND UserID=@UserID   
         END TRY
        BEGIN CATCH
	   EXEC dbo.uspErrorHandling;
  END CATCH;
 END;

GO

