

CREATE PROCEDURE [USP_AI_Get_RequirementJobDescription] 
/*
Author		 : Sandip Patel.
Updated On	 : 08 April 2022
Description	 : Get Requirement job Description.
Parameters	 : EXEC [USP_AI_Get_RequirementJobDescription]  '75052'
DECLARE 
*/
@RequirementID   INT  = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
			 
			SELECT [RequirementJobDescription], 
					[RequirementID]
			FROM [dbo].[RequirementMaster] WITH(NOLOCK)
				WHERE [RequirementID] = @RequirementID

             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

