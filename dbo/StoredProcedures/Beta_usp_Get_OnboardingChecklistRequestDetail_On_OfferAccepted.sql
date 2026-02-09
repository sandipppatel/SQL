CREATE PROCEDURE [Beta_usp_Get_OnboardingChecklistRequestDetail_On_OfferAccepted]
-- =============================================
-- Author:		Haresh Kyada
-- Create date:	06/24/2021
-- Description:	Get request detail on offer accepted edit
-- =============================================
@CompanyID TINYINT=0
,@OfferAcceptedID INT=0
,@OnboardingCheckListMasterID INT = 0
AS
     BEGIN
         -- SET NOCOUNT ON added to prevent extra result sets from
         -- interfering with SELECT statements.
         SET NOCOUNT ON;
         BEGIN TRY
             SELECT OCRD.OnboardingChecklistRequestDetailID
					,OCRD.OnboardingCheckListMasterID
					,OCRD.KeyID
					,OCRD.Value
					,OCRD.CreatedBy
					,OCRD.CreatedOn
					,OCRD.UpdatedBy
					,OCRD.UpdatedOn
					,OCRD.OfferAcceptedID					
                    ,RTC.Label AS FieldName,
                    RTC.Type AS FieldType,					
					Count(0) OVER() AS TotalCount
             FROM OnboardingChecklistRequestDetail OCRD WITH(NOLOCK)
                  INNER JOIN RequestTypeControl RTC WITH(NOLOCK) 
					ON RTC.RequestTypeControlID = OCRD.[KeyID]
             WHERE OCRD.OnboardingCheckListMasterID= @OnboardingCheckListMasterID
				AND OCRD.OfferAcceptedID=@OfferAcceptedID
				AND OCRD.CompanyID=@CompanyID
             ORDER BY RTC.SortOrder,RTC.Label;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
         SET NOCOUNT OFF;
     END;

GO

