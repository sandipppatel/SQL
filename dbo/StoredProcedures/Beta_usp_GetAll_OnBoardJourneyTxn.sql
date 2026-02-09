CREATE PROCEDURE [Beta_usp_GetAll_OnBoardJourneyTxn]
	-- =============================================
-- Author :HARESH KYADA 
-- Create date	: 09/13/2020
-- =============================================
@OfferAcceptedID INT=0
,@CompanyID INT=0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT
		SELECT om.OnboardJourneyID
			,JourneyTitle
			,OfferAcceptedID
			,Comment
			,txn.UserID
			,um.DisplayUserName
			,CreatedDate=Convert(varchar(12),UM.CreatedDate,101)
			,om.CompanyID
		FROM OnboardJourneyMaster om WITH (NOLOCK)
		LEFT JOIN OnBoardJourneyTxn txn WITH(NOLOCK)
			ON om.OnboardJourneyID=txn.OnboardJourneyID
				AND OfferAcceptedID=@OfferAcceptedID
		LEFT JOIN UserMaster UM WITH(NOLOCK)
			ON UM.UserID=txn.UserID
		WHERE om.CompanyID=@CompanyID 
		
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

