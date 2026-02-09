CREATE PROCEDURE [USP_AI_Get_RequirementJobTitle] 
/*
Author		 : Jeevanshu Dua.
Updated On	 : 18 November 2022
Description	 : Get Requirement job title.
Parameters	 : EXEC [USP_AI_Get_RequirementJobTitle]  '75052'
DECLARE 
*/
@RequirementID   INT  = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
			 
			SELECT  RM.[RequirementID], JM.[JobTitleText]
			FROM [dbo].[RequirementMaster] as RM WITH(NOLOCK)
				INNER JOIN  [JobTitleMaster] as JM WITH(NOLOCK) on JM.[JobTitleID] = RM.[JobTitleID] WHERE [RequirementID] = @RequirementID

             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

