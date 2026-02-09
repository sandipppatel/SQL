
CREATE PROCEDURE [Usp_IU_Replica_Feedback]
-- =============================================
-- Author: Sandip Patel
-- Create date	: 21-Aug-18
-- Description	: Insert or update Replica_Feedback for individual 
-- Parameters	: Exec [Usp_IU_Replica_Feedback] 
-- =============================================
@FeedbackID            INT          = 0,
@CreatedBy             INT          = 0,
@Description           VARCHAR(MAX) = '',
@FeedbackTypeID        INT          = 0,
@FeedbackStatusID      INT          = 0,
@SeverityTypeID        INT          = 0,
@Reason                VARCHAR(MAX) = '',
@Implicationofnoaction VARCHAR(MAX) = ''
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             DECLARE @ID INT= 0;

             IF(@FeedbackID > 0)
                 BEGIN

				SET IDENTITY_INSERT	[dbo].Replica_Feedback ON;

                     INSERT INTO [dbo].Replica_Feedback
                     (FeedbackID,
				  CreatedBy,
                      CreateDate,
                      Description,
                      SeverityTypeID,
                      FeedbackTypeID,
                      Reason,
                      Implicationofnoaction,
                      FeedbackStatusID
                     )
                     VALUES
                     (@FeedbackID,
				  @CreatedBy,
                      GETDATE(),
                      RTRIM(LTRIM(isnull(@Description, ''))),
                      @SeverityTypeID,
                      @FeedbackTypeID,
                      RTRIM(LTRIM(isnull(@Reason, ''))),
                      RTRIM(LTRIM(isnull(@Implicationofnoaction, ''))),
                      @FeedbackStatusID
                     )

				 SET IDENTITY_INSERT [dbo].Replica_Feedback OFF;
                 END;
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

