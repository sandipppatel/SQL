
CREATE PROCEDURE [Usp_SC_GetAll_OfferReceivedDocument]
	-- =============================================
	-- Author		: HARESH KYADA
	-- Create date	: 28 JUL 2022
	-- Description	: Get All document uploded on Offer received
	-- =============================================
@OfferReceivedInformationID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

			SELECT OD.OfferReceivedDocumentID
				,OD.OfferReceivedInformationID
				,OD.AttachedDocument
				,OD.AttachmentName
				,OD.DocumentExtension
				,OD.DocumentType
				--,OD.CreatedBy
				,OD.CreatedDate
				,OD.CompanyID
				,UM.DisplayUserName
			FROM OfferReceivedDocument OD WITH(NOLOCK)
			INNER JOIN UserMaster UM WITH(NOLOCK)
				ON UM.UserID=OD.CreatedBy
			WHERE OfferReceivedInformationID=@OfferReceivedInformationID					
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

