CREATE PROCEDURE [Beta_Usp_IsExists_IndustryTypeMaster] 

/*
Author		:	Drashti Patel
Created ON.	:	11th  June 2020
Description :	check whether Industry Type Name exist at IndustryTypeMaster
Parameter	:	EXEC[Beta_Usp_IsExists_IndustryTypeMaster] 1,'Test tempate1'
*/

@IndustryTypeID   INT          = 0,
@IndustryTypeName VARCHAR(100) = NULL
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             IF(@IndustryTypeName <> ''
                AND @IndustryTypeName IS NOT NULL)
                 BEGIN
                     SELECT ISNULL(
                                  (
                                      SELECT IndustryTypeID
                                      FROM IndustryTypeMaster CM WITH (NOLOCK)
                                      WHERE IndustryTypeName = @IndustryTypeName
                                            AND ((@IndustryTypeID <> 0
                                                  AND IndustryTypeID <> @IndustryTypeID)
                                                 OR (@IndustryTypeID = 0
                                                     AND 1 = 1))
                                  ), 0);
                 END;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

