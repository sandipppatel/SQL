CREATE PROCEDURE [Beta_Usp_Career_IsExists_HeaderTemplateName] 

/*
Author		:	Drashti Patel
Created ON.	:	2nd June 2020
Description :	check whether Header template Name exist at HeaderTemplateMaster
Parameter	:	EXEC[Beta_Usp_Career_IsExists_HeaderTemplateName] 1,'Test tempate1'
*/

@HeaderTemplateID   INT          = 0,
@HeaderTemplateName VARCHAR(200) = NULL
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             IF(@HeaderTemplateName <> ''
                AND @HeaderTemplateName IS NOT NULL)
                 BEGIN
                     SELECT ISNULL(
                                  (
                                      SELECT HeaderTemplateID
                                      FROM HeaderTemplateMaster CM WITH (NOLOCK)
                                      WHERE HeaderTemplateName = @HeaderTemplateName
                                            AND ((@HeaderTemplateID <> 0
                                                  AND HeaderTemplateID <> @HeaderTemplateID)
                                                 OR (@HeaderTemplateID = 0
                                                     AND 1 = 1))
                                  ), 0);
                 END;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

