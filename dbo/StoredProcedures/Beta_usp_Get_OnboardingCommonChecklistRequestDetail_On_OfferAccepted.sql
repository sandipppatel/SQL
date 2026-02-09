CREATE PROCEDURE [Beta_usp_Get_OnboardingCommonChecklistRequestDetail_On_OfferAccepted]
-- =============================================
-- Author:		sweta rana
-- Create date:	2022-09-28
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
             SELECT OCRD.OnboardingCommonChecklistRequestDetailID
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
					OCRD.Comments,				
					Count(0) OVER() AS TotalCount
             FROM OnboardingCommonChecklistRequestDetail OCRD WITH(NOLOCK)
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

