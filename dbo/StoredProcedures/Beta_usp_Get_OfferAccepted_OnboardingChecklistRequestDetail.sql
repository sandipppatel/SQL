
CREATE PROCEDURE [Beta_usp_Get_OfferAccepted_OnboardingChecklistRequestDetail]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 06/28/2021		
	-- EXEC  Beta_usp_Get_OfferAccepted_OnboardingChecklistRequestDetail 1,3150,1
	-- =============================================
	@CompanyID tinyint=0
	,@OfferAcceptedID INT=0
	,@OnboardingCheckListMasterID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		select controls.Label,OACR.Value,OACR.OnboardingChecklistRequestDetailID 
		,FieldType=''
		from OnboardingChecklistRequestDetail OACR WITH(NOLOCK)
		inner join RequestTypeControl controls WITH(NOLOCK)
			on controls.RequestTypeControlID=OACR.KeyID
		WHERE OACR.OfferAcceptedID=@OfferAcceptedID
			AND OACR.CompanyID=@CompanyID
			AND OACR.OnboardingCheckListMasterID=@OnboardingCheckListMasterID
			AND OACR.OnboardingChecklistRequestDetailID NOT IN(select OnboardingChecklistRequestDetailID FROM OnBoradingChecklistRequestDetailFile WITH(NOLOCK))
		union all
		select FileName as Label
		,STR(OnBoradingChecklistRequestDetailFileID) as value
		,details.OnboardingChecklistRequestDetailID 
		,FieldType='Files'
		from OnBoradingChecklistRequestDetailFile files  WITH(NOLOCK)
		INNER JOIN OnboardingChecklistRequestDetail details  WITH(NOLOCK)
			on details.OnboardingChecklistRequestDetailID=files.OnboardingChecklistRequestDetailID
			WHERE details.OfferAcceptedID=@OfferAcceptedID
			AND details.CompanyID=@CompanyID
			AND details.OnboardingCheckListMasterID=@OnboardingCheckListMasterID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

