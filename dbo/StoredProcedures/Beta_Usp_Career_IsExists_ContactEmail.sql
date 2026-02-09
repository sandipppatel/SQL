CREATE PROCEDURE [Beta_Usp_Career_IsExists_ContactEmail] 

/*
Author		:	Drashti Patel
Created ON.	:	14th June 2020
Description :	check whether Contact List Name exist at ContactMaster
Parameter	:	EXEC[Beta_Usp_Career_IsExists_ContactEmail] 0,3,'bhavesh@rangam.com'
*/

@ContactID     INT          = 0,
@ContactListID INT          = 0,
@ContactEmail  VARCHAR(255) = NULL
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             IF(@ContactEmail <> ''
                AND @ContactEmail IS NOT NULL
                AND @ContactListID <> 0)
                 BEGIN
                     SELECT ISNULL(
                                  (
                                      SELECT ContactID
                                      FROM ContactMaster CM WITH (NOLOCK)
                                      WHERE Email = @ContactEmail
                                            AND ContactListID = @ContactListID
                                            AND ((@ContactID <> 0
                                                  AND ContactID <> @ContactID)
                                                 OR (@ContactID = 0
                                                     AND 1 = 1))
                                  ), 0);
                 END;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

