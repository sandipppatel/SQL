
CREATE PROCEDURE [Usp_SC_CheckPromoCode]

-- =============================================
-- Author:		Vaibhavi Raval
-- Create date:	19-02-2018
-- Description:	Check if promocode is valid
-- EXEC [Usp_SC_CheckPromoCode] 'VQF'
-- =============================================


-- Add the parameters for the stored procedure here
@PromoCode VARCHAR(15) = NULL
AS
     BEGIN
         -- SET NOCOUNT ON added to prevent extra result sets from
         -- interfering with SELECT statements.        
         BEGIN TRY
             SET NOCOUNT ON;
             -- Insert statements for procedure here

             IF EXISTS
             (
                 SELECT 1
                 FROM RegisterCode
                 WHERE RegisterCode = @PromoCode
             )
                 BEGIN
                     IF EXISTS
                     (
                         SELECT 1
                         FROM RegisterCode
                         WHERE RegisterCode = @PromoCode
                               AND IsActive = 0
                     )
                         BEGIN
                             SELECT 0 AS Valid;
                             RETURN;
                         END;
                     ELSE
                     IF EXISTS
                     (
                         SELECT 1
                         FROM RegisterCode
                         WHERE RegisterCode = @PromoCode
                               AND IsActive = 1
                               AND CAST(ExpiryDate AS DATE) < CAST(GETDATE() AS DATE)
                     )
                         BEGIN
                             SELECT 0 AS Valid;
                             RETURN;
                         END;
                     ELSE
                     IF EXISTS
                     (
                         SELECT 1
                         FROM RegisterCode
                         WHERE RegisterCode = @PromoCode
                               AND IsActive = 1
                               AND CAST(ExpiryDate AS DATE) >= CAST(GETDATE() AS DATE)
                     )
                         BEGIN
                             SELECT 1 AS Valid,
                                    RegisterCode
                             FROM RegisterCode
                             WHERE RegisterCode = @PromoCode;
                             RETURN;
                         END;;
                 END;
             ELSE
                 BEGIN
                     SELECT 0 AS Valid;
                     RETURN;
                 END;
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

