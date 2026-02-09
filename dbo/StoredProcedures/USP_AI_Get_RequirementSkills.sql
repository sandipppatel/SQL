
CREATE PROCEDURE [USP_AI_Get_RequirementSkills] 
/*
Author		 : Jeevanshu Dua.
Updated On	 : 16 November 2022
Description	 : Get Requirement job Description.
Parameters	 : EXEC [USP_AI_Get_RequirementSkills] 51389
DECLARE 
*/
@RequirementID   INT  = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
			 
			SELECT [RequirementID], 
			[SkillParsedID]
					
			FROM [dbo].[RequirementSkills] WITH(NOLOCK)
				WHERE [RequirementID] = @RequirementID

             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

