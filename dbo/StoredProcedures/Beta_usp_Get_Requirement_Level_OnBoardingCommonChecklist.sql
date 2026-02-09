

CREATE PROCEDURE [Beta_usp_Get_Requirement_Level_OnBoardingCommonChecklist]
-- =============================================
-- Author:		Haresh Kyada
-- Create date:	06/23/2021
-- Description:	To get checklist with controls for client department and location wise
-- EXEC Beta_usp_GetAll_Requirement_Level_OnBoardingChecklist 2469
-- =============================================
-- Add the parameters for the stored procedure here
@RequirementID   INT = 0
,@OfferAcceptedID INT = 0
,@CompanyID TINYINT=-0
AS
     BEGIN
         -- SET NOCOUNT ON added to prevent extra result sets from
         -- interfering with SELECT statements.
         SET NOCOUNT ON;         
         BEGIN TRY
             DECLARE  @ClientID INT = 0;
             SELECT @ClientID = RM.ClientID
             FROM RequirementMaster RM WITH (NOLOCK)
				 WHERE RM.CompanyID=@CompanyID
					AND RM.RequirementID = @RequirementID;

             SELECT DISTINCT OC.OnboardingCheckListMasterID,
                    OC.OnboardingCheckListName,
                    OCM.ClientID,
                    OC.IsActive,
                    CM.ClientName,
                    COUNT(0) OVER() AS TotalCount
            FROM OnboardingCheckListMaster OC WITH (NOLOCK)
			INNER JOIN OnboardingCommonChecklistMappingTxn OCM WITH (NOLOCK) 
				ON OCM.OnboardingCheckListMasterID= OC.OnboardingCheckListMasterID
            INNER JOIN ClientMaster CM WITH (NOLOCK) ON Cm.ClientID = OCM.ClientID
            WHERE OC.CompanyID=@CompanyID
				AND OCM.ClientID = @ClientID;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
         SET NOCOUNT OFF;
     END;

GO

