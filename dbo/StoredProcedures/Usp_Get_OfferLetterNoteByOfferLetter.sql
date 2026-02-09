-- =============================================
-- Author:		Haresh Kyada
-- Create date: 06-12-2015
-- Description: Get Usp_Get_OfferLetterNoteByOfferLetter
-- Parameters	:	Exec [Usp_Get_OfferLetterNoteByOfferLetter]  1
-- =============================================
CREATE PROCEDURE [Usp_Get_OfferLetterNoteByOfferLetter]
	@OfferLetterTypeID INT =0	
	
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
	
	select  ctm.OfferLetterNote from OfferLetterMaster ctm WITH(NOLOCK)
		inner join OfferLetterType cm WITH(NOLOCK)
		on cm.OfferLetterTypeID=ctm.OfferLetterTypeID
		where ctm.OfferLetterTypeID=@OfferLetterTypeID
			and ctm.IsActive=1
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
	END CATCH;
END

GO

