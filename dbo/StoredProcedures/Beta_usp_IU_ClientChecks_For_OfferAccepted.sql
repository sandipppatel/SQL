

CREATE PROCEDURE [Beta_usp_IU_ClientChecks_For_OfferAccepted]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 01/29/2019
-- Description	: Insert or update User ClientChecks for individual 
-- =============================================
@OfferAcceptedID INT = 0
,@ClientDivisionID INT = 0
,@CreatedOrModifiedBy INT = 0
,@CompanyID TINYINT=0
,@Checks Beta_ClientCheckOnOfferAcceptedType READONLY
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		If (@ClientDivisionID = 0)
		BEGIN
			Set @ClientDivisionID = NULL;
		END
		
		INSERT INTO UserClientChecks (ClientCheckID
			,OfferAcceptedID
			,IsChecked
			,UserComment
			,ClientDivisionID
			,CreatedBy
			,CreatedDate
			,CompanyID
			)
		SELECT a.ClientCheckID
			,@OfferAcceptedID
			,a.IsChecked
			,a.UserComment
			,@ClientDivisionID
			,@CreatedOrModifiedBy
			,GETDATE()
			,@CompanyID
		FROM @Checks a
		WHERE a.UserClientCheckID = 0 OR a.UserClientCheckID IS NULL
		
		UPDATE [dbo].[UserClientChecks]
					SET ClientCheckID=a.ClientCheckID
			,OfferAcceptedID=@OfferAcceptedID
			,IsChecked=a.IsChecked
			,UserComment=a.UserComment
			,ClientDivisionID=@ClientDivisionID
			,ModifiedBy=@CreatedOrModifiedBy
			,ModifiedDate=GETDATE()			
		FROM @Checks a
		WHERE a.UserClientCheckID<> 0 AND a.UserClientCheckID IS NOT NULL
		AND a.UserClientCheckID= [UserClientChecks].UserClientCheckID
		AND UserClientChecks.CompanyID=@CompanyID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

