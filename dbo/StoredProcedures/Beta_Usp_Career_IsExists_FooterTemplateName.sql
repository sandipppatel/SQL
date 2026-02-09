
CREATE PROCEDURE [Beta_Usp_Career_IsExists_FooterTemplateName] 

/*
Author		:	Drashti Patel
Created ON.	:	2nd June 2020
Description :	check whether Footer template Name exist at FooterTemplateMaster
Parameter	:	EXEC[Beta_Usp_Career_IsExists_FooterTemplateName] 1,'Test tempate1'
*/

@FooterTemplateID   INT          = 0,
@FooterTemplateName VARCHAR(200) = NULL
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             IF(@FooterTemplateName <> ''
                AND @FooterTemplateName IS NOT NULL)
                 BEGIN
                     SELECT ISNULL(
                                  (
                                      SELECT FooterTemplateID
                                      FROM FooterTemplateMaster CM WITH (NOLOCK)
                                      WHERE FooterTemplateName = @FooterTemplateName
                                            AND ((@FooterTemplateID <> 0
                                                  AND FooterTemplateID <> @FooterTemplateID)
                                                 OR (@FooterTemplateID = 0
                                                     AND 1 = 1))
                                  ), 0);
                 END;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

