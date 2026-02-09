

CREATE PROCEDURE [Beta_usp_GetAll_Requirement_Level_OnBoardingChecklist]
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
             DECLARE @DepartmentID INT= 0, @ZIPCodeID INT= 0, @ClientID INT = 0;
             SELECT @DepartmentID = DepartmentID,
                    @ZIPCodeID = Z.ZIPCodeID,
					@ClientID = RM.ClientID
             FROM RequirementMaster RM WITH (NOLOCK)
                  INNER JOIN RequirementLocation RL WITH (NOLOCK) ON RM.RequirementID = RL.RequirementID
                  INNER JOIN AddressMaster AM WITH (NOLOCK) ON AM.AddressID = RL.AddressID
                  INNER JOIN ZIPCodeMaster Z WITH (NOLOCK) ON Z.ZIPCodeID = AM.ZIPCodeID
				 WHERE RM.CompanyID=@CompanyID
					AND RM.RequirementID = @RequirementID;

             SELECT DISTINCT OC.OnboardingCheckListMasterID,
                    OC.OnboardingCheckListName,
                    OCM.ClientID,
                    OC.IsActive,
                    CASE WHEN @OfferAcceptedID = 0 THEN NULL ELSE CAST(OCD.StartDate AS DATE) END AS StartDate,
                    CASE WHEN @OfferAcceptedID = 0 THEN NULL ELSE CAST(OCD.EndDate AS DATE) END AS EndDate,
                    CM.ClientName,
                    COUNT(0) OVER() AS TotalCount
            FROM OnboardingCheckListMaster OC WITH (NOLOCK)
			INNER JOIN OnboardingCheckListClientMappingTxn OCM WITH (NOLOCK) 
				ON OCM.OnboardingCheckListMasterID= OC.OnboardingCheckListMasterID
            INNER JOIN ClientMaster CM WITH (NOLOCK) ON Cm.ClientID = OCM.ClientID
            LEFT JOIN OfferAcceptedChecklistDateTxn OCD WITH (NOLOCK) 
				ON OC.OnboardingCheckListMasterID= OCD.OnboardingCheckListMasterID
					AND ((@OfferAcceptedID > 0 AND OfferAcceptedID = @OfferAcceptedID)
						OR (@OfferAcceptedID = 0
                        AND 1 = 1))
            WHERE OC.IsActive = 1 and ocm.IsActive=1
				AND OC.CompanyID=@CompanyID
				AND OCM.DepartmentID = @DepartmentID
				AND OCM.ZipCodeID= @ZIPCodeID 
				AND OCM.ClientID = @ClientID;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
         SET NOCOUNT OFF;
     END;

GO

