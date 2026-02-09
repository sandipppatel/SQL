CREATE PROCEDURE [Beta_usp_Get_OfferAcceptedClientCommentTxn] 
--------------------------------------------------------
--Author		: Haresh Kyada
--Created On	: 08/06/2021
--Description	: Offer accepetd client update comments by Offer
--Parameters	: EXEC  [dbo].[Beta_usp_Get_OfferAcceptedClientCommentTxn] 
------------------------------------------------------------
@CompanyID TINYINT=0
,@OfferAcceptedID INT = 0
AS
BEGIN
  BEGIN TRY
    SET NOCOUNT ON
		
		SELECT OAC.ClientComments
					,CreatedBy=UM.DisplayUserName 
					,OAC.CreatedDate 
				FROM OfferAcceptedClientCommentTxn OAC WITH(NOLOCK) 
				INNER JOIN UserMaster UM WITH(NOLOCK)
					ON UM.UserID=OAC.CreatedBy
				WHERE OAC.OfferAcceptedID=@OfferAcceptedID AND OAC.CompanyID=@CompanyID
				ORDER BY OAC.CreatedDate DESC		
	SET NOCOUNT OFF
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

