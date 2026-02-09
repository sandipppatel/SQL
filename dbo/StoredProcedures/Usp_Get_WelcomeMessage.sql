CREATE PROCEDURE [Usp_Get_WelcomeMessage]
-- =============================================
-- Author: Sandip Patel
-- Create date	: 30-May-2018
-- Description	: WelcomeMessage For RTN App.
-- Parameters	: Exec [Usp_Get_WelcomeMessage]  
-- =============================================
 @ID INT = 0 
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             SELECT TemplateFile
             FROM TemplateMaster WITH (NOLOCK)
             WHERE TemplateTitle = 'Welcome Message'
                   AND TemplateTypeID = 9;
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

