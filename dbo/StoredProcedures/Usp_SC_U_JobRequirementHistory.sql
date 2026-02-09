
CREATE PROCEDURE[Usp_SC_U_JobRequirementHistory]
-- =============================================
-- Author:		Vishakha Thorave
-- Create date:	21/04/2021
-- Description:	Get Job Requirements
-- EXEC Usp_SC_Get_JobRequirements 3762
-- =============================================
-- Add the parameters for the stored procedure here
@RequirementID INT = 0,
@TalentChannelID INT = 0
AS
     BEGIN
         SET NOCOUNT ON;
            BEGIN TRY

		   declare @JobCollectionID int = 0;
	 
			SELECT * FROM JobCollectionLog WITH(NOLOCK)
			WHERE JobCollectionID =(SELECT JobCollectionID FROM JobPostTxn WITH(NOLOCK) WHERE 
					      RequirementID =@RequirementID 
						 and TalentChannelID=@TalentChannelID)			 				
            END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
         SET NOCOUNT OFF;
     END

GO

