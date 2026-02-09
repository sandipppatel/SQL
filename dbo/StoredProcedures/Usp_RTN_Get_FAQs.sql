


-- =============================================
-- Author:		Vaibhavi Raval
-- Create date:	25/12/2017
-- Description:	Get all FAQs
-- =============================================
CREATE PROCEDURE [Usp_RTN_Get_FAQs]
-- Add the parameters for the stored procedure her
@FAGID int = 0  
AS
     BEGIN
         -- SET NOCOUNT ON added to prevent extra result sets from
         -- interfering with SELECT statements.
         SET NOCOUNT ON;

         -- Insert statements for procedure here
         BEGIN TRY
             SELECT FAQId,
                    Question,
                    Answer
             FROM FAQ F WITH (NOLOCK)
             GROUP BY FAQId,
                      Question,
                      Answer
                      
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

