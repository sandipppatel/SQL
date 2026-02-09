CREATE PROCEDURE [Beta_Usp_Career_IsExists_ContactListName] 

/*
Author		:	Drashti Patel
Created ON.	:	13th June 2020
Description :	check whether Contact List Name exist at ContactListMaster
Parameter	:	EXEC[Beta_Usp_Career_IsExists_ContactListName] 1,'Test tempate1'
*/

@ContactListID   INT          = 0,
@ContactListName VARCHAR(200) = NULL
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             IF(@ContactListName <> ''
                AND @ContactListName IS NOT NULL)
                 BEGIN
                     SELECT ISNULL(
                                  (
                                      SELECT ContactListID
                                      FROM ContactListMaster CM WITH (NOLOCK)
                                      WHERE ContactListName = @ContactListName
                                            AND ((@ContactListID <> 0
                                                  AND ContactListID <> @ContactListID)
                                                 OR (@ContactListID = 0
                                                     AND 1 = 1))
                                  ), 0);
                 END;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

