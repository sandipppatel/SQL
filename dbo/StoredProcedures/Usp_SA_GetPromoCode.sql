
CREATE PROCEDURE [Usp_SA_GetPromoCode]

-- =============================================
-- Author:	  Vaibhavi Raval
-- Create date:  20-02-2018
-- Description:  Get promocode details
-- EXEC Usp_SA_GetPromoCode
-- =============================================
-- Add the parameters for the stored procedure here	
@PromoCode INT = NULL
AS
     BEGIN
         -- SET NOCOUNT ON added to prevent extra result sets from
         -- interfering with SELECT statements.
         BEGIN TRY
             SET NOCOUNT ON;

             -- Insert statements for procedure here
             SELECT TOP 1 RegisterCodeId,
                          RegisterCode,
                          ExpiryDate,
                          IsActive,
                          DiscountValue,
                          [Message]
             FROM RegisterCode
             WHERE IsActive = 1;                   
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             IF @@TRANCOUNT > 0
                 BEGIN
                     EXEC uspErrorHandling;
                 END;
         END CATCH;
     END;

GO

