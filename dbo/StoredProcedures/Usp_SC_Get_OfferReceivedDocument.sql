
CREATE PROCEDURE [Usp_SC_Get_OfferReceivedDocument]
	-- =============================================
	-- Author		: HARESH KYADA
	-- Create date	: 28 JUL 2022
	-- Description	: Get document uploded on Offer received
	-- =============================================
@OfferReceivedDocumentID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

			SELECT OD.OfferReceivedDocumentID
				,OD.OfferReceivedInformationID
				,OD.AttachmentName
				,OD.AttachedDocument
				,OD.DocumentExtension
				,OD.DocumentType
				,OD.CreatedBy
				,OD.CreatedDate
				,OD.CompanyID
				,UM.DisplayUserName
			FROM OfferReceivedDocument OD WITH(NOLOCK)
			INNER JOIN UserMaster UM WITH(NOLOCK)
				ON UM.UserID=OD.CreatedBy
			WHERE OD.OfferReceivedDocumentID=@OfferReceivedDocumentID					
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

