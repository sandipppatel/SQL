CREATE PROCEDURE [Beta_Usp_Career_IU_COVID19Subscribe]
-- =============================================
-- Author : Bhavesh Rabari
-- Create date : 30-Apr-2020
-- Description : Insert/update COVID 19  subscribe from Rangam
-- EXEC [Beta_Usp_Career_IU_COVID19Subscribe] 3,'Bhavesh Rabari','aksh@gmail.com22',1,'IP'
-- =============================================


@CovidSubscribeID INT          = 0,
@FullName         VARCHAR(350) = NULL,
@Email            VARCHAR(350) = NULL,
@SubscribeStatus  INT          = NULL,
@IPAddress        VARCHAR(350) = NULL
AS
     BEGIN
         BEGIN TRY
             -- SET NOCOUNT ON added to prevent extra result sets from
             SET NOCOUNT ON;
             DECLARE @ResultMsg VARCHAR(200)= NULL;
             DECLARE @ID INT= 0;
             SET @ID =
             (
                 SELECT top 1 CovidSubscribeID
                 FROM COVID19Subscribe WITH (NOLOCK)
                 WHERE Email = @Email
             );
             
             IF(@ID > 0)
                 BEGIN
                     UPDATE [dbo].[COVID19Subscribe]
                       SET
                           SubscribeStatus = @SubscribeStatus,
                           IPAddress = @IPAddress,
                           ModifiedDate = GETDATE()
                     WHERE CovidSubscribeID = @CovidSubscribeID;
                     SET @ID = @CovidSubscribeID;
				 IF (@SubscribeStatus=2)
				 BEGIN
				 SET @ResultMsg = 'You have successfully Unsubscribed';
				 END;
				 ELSE
				 BEGIN
				 SET @ResultMsg = 'You are already Subscribed';
				 END;
                 END;
             ELSE
                 BEGIN
                     INSERT INTO [dbo].[COVID19Subscribe]
                     (FullName,
                      Email,
                      SubscribeStatus,
                      CreatedDate,
                      IPAddress
                     )
                     VALUES
                     (RTRIM(LTRIM(@FullName)),
                      RTRIM(LTRIM(@Email)),
                      1,
                      GETDATE(),
                      @IPAddress
                     );
                     SET @ID = IDENT_CURRENT('[COVID19Subscribe]');
                     SET @ResultMsg = 'You have successfully subscribed';
                 END;
             SELECT @ID AS ID,
                    @ResultMsg AS Result;
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
         END CATCH;
     END;

GO

