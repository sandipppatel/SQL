

CREATE PROCEDURE [USP_AI_InsertInto_SkillRecommendation] 
--===========================================================
-- Author		: Sunil Jadhav
-- Create date	: 02 May 2022
-- Description	: Insert RequiremnetSkills 
-- Parameters	: Exec [USP_AI_InsertInto_SkillRecommendation]
--============================================================
--Change History 
--SR.No       Changed By         Date              Reason                Changes 
-- 1)         Sunil Jadhav      26 May 2022        AI team requirement   Return SkillRecommendationID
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
                           INSERT INTO dbo.SkillRecommendation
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
			  SELECT SkillRecommendationID FROM dbo.SkillRecommendation WITH(NOLOCK) WHERE RequirementID =@RequirementID AND UserID=@UserID   
         END TRY
        BEGIN CATCH
	   EXEC dbo.uspErrorHandling;
  END CATCH;
 END;

GO

