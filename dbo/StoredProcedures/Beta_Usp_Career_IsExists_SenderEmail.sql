CREATE PROCEDURE [Beta_Usp_Career_IsExists_SenderEmail]

/*
Author		:	Drashti Patel
Created ON.	:	4th June 2020
Description :	check whether Sender Email  exist at SenderMaster
Parameter	:	EXEC[Beta_Usp_Career_IsExists_SenderEmail] 1,'Test tempate1'
*/

@SenderID    INT          = 0,
@SenderEmail VARCHAR(255) = NULL
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             IF(@SenderEmail <> ''
                AND @SenderEmail IS NOT NULL)
                 BEGIN
                     SELECT ISNULL(
                                  (
                                      SELECT SenderID
                                      FROM SenderMaster WITH (NOLOCK)
                                      WHERE SenderEmail = @SenderEmail
                                            AND ((@SenderID <> 0
                                                  AND SenderID <> @SenderID)
                                                 OR (@SenderID = 0
                                                     AND 1 = 1))
                                  ), 0);
                 END;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

