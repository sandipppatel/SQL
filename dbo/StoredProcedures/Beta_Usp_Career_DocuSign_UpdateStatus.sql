

CREATE PROCEDURE [Beta_Usp_Career_DocuSign_UpdateStatus]
-- =============================================
-- Author:		Vaibhavi Raval
-- Create date:	22-05-2019
-- Description:	To update IsActive=0 when envelope is expired
-- =============================================

-- Add the parameters for the stored procedure here
@EnvelopeID VARCHAR(500) = NULL
AS
     BEGIN
         -- SET NOCOUNT ON added to prevent extra result sets from
         -- interfering with SELECT statements.
         SET NOCOUNT ON;
         -- Insert statements for procedure here
         BEGIN TRY
             IF @EnvelopeID IS NOT NULL
                AND @EnvelopeID <> ''
                AND EXISTS
             (
                 SELECT 1
                 FROM DocuSignClientTxn WITH (NOLOCK)
                 WHERE EnvelopeId = @EnvelopeID
             )
                 BEGIN
                     UPDATE DocuSignClientTxn
                       SET
                           IsActive = 0
                     WHERE EnvelopeId = @EnvelopeID;
                 END;
             SELECT @EnvelopeID;
         END TRY
         BEGIN CATCH
             SELECT 0;
             EXEC uspErrorHandling;
         END CATCH;
         SET NOCOUNT OFF;
     END;

GO

