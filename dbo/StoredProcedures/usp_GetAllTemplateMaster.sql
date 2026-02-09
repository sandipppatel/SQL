CREATE PROCEDURE [usp_GetAllTemplateMaster]
/*
Author		: Sandip Patel.
Updated NO  : 05/01/2016
Description : Retrive the Template List based on Template Type 
*/
@TemplateTypeID int = 0
AS
BEGIN
	BEGIN TRY
		IF (@TemplateTypeID is not null and @TemplateTypeID <> 0)
		BEGIN
			SELECT TemplateID, TemplateTitle 
			FROM TemplateMaster WITH(NOLOCK) 
			WHERE TemplateTypeID = @TemplateTypeID 
			ORDER BY TemplateTitle
			OPTION(RECOMPILE);
		END				
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

