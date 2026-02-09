

CREATE PROCEDURE [Beta_usp_GetAll_OnBoardingCommonChecklist]
-- =============================================
-- Author:		Sweta rana
-- Create date:	1 Aug 2022
-- Description:	To get Common checklist with controls for client 
-- EXEC Beta_usp_GetAll_OnBoardingCommonChecklist 23
-- =============================================
-- Add the parameters for the stored procedure here
@ClientID   INT = 0
,@CompanyID TINYINT=-0
AS
     BEGIN
         -- SET NOCOUNT ON added to prevent extra result sets from
         -- interfering with SELECT statements.
         SET NOCOUNT ON;         
         BEGIN TRY
             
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
            WHERE OC.IsActive = 1 
				AND OC.CompanyID=@CompanyID
				AND OCM.ClientID = @ClientID;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
         SET NOCOUNT OFF;
     END;

GO

