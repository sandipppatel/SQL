CREATE PROCEDURE [Beta_Usp_Career_IsExist_TshirtOrder] 

/*
Author		:	Apeksha Patel
Created ON.	:	07-July-2020
Description :	check whether tshirt order exist for same email or phone number 
Parameter	:	exec [Beta_Usp_Career_IsExist_TshirtOrder] @Email = 'apekshapatel@rangam.com'
			    exec [Beta_Usp_Career_IsExist_TshirtOrder] @Email=N'chowsonya@yahoo.com'
				exec [Beta_Usp_Career_IsExist_TshirtOrder]'7327546142',Null,870090
				exec [Beta_Usp_Career_IsExist_TshirtOrder] '','',0
				exec [Beta_Usp_Career_IsExist_TshirtOrder]'7327546142','tuna7@comcast.net',0
*/

@Phone                     VARCHAR(15)  = NULL,
@Email                     VARCHAR(255) = NULL,
@EventID                     int = 0,
@SiacwsTshirtOrderMasterID INT          = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             DECLARE @ID INT= 0;
             SET @ID =
             (
                 SELECT TOP 1 SiacwsTshirtOrderMasterID
                 FROM SiaCwsTshirtOrderMaster sia WITH (Nolock)
                 WHERE(Email = CASE
                                   WHEN @Email <> ''
                                        AND @Email IS NOT NULL
                                   THEN @Email
                               END
                       OR Phone = CASE
                                      WHEN @Phone <> ''
                                           AND @Phone IS NOT NULL
                                      THEN @Phone
                                  END)
                      AND SiacwsTshirtOrderMasterID <> @SiacwsTshirtOrderMasterID
					  AND sia.MedimasterID=@EventID
								
             );
             IF(@ID = 0
                OR @ID IS NULL)
                 BEGIN
                     SET @ID =
                     (
                         SELECT TOP 1 SiacwsTshirtOrderMasterID
                         FROM SiaCwsTshirtOrderTxn siatxn WITH (Nolock)
                         WHERE(Email = CASE
                                           WHEN @Email <> ''
                                                AND @Email IS NOT NULL
                                           THEN @Email
                                       END
                               OR Phone = CASE
                                              WHEN @Phone <> ''
                                                   AND @Phone IS NOT NULL
                                              THEN @Phone
                                          END)
							  AND SiacwsTshirtOrderMasterID <> @SiacwsTshirtOrderMasterID
                     );
                 END;
             IF(@ID IS NULL)
                 BEGIN
                     SET @ID = 0;
                 END;
             ELSE
             IF(@ID > 0)
                 BEGIN
                     SET @ID = @ID;
                 END;
             SELECT @ID;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

