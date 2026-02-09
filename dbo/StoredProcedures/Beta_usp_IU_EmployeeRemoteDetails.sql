CREATE PROCEDURE [Beta_usp_IU_EmployeeRemoteDetails]
-- =============================================
-- Author		: Sweta Rana
-- Create date	: 31-03-2020
-- Description	: Insert or update Employee Remote Details
-- Parameters	: 
-- =============================================
@EmployeeRemoteDetailsID INT      = 0,
@EmploymentOAtxnID       INT      = 0,
@IsRemote                BIT      = 0,
@RemoteStartDate         DATETIME = NULL,
@RemoteEndDate           DATETIME = NULL,
@IsEssential             BIT      = 0,
@IsRequiredOffSite       BIT      = 0,
@CreatedDate             DATETIME = NULL,
@CreatedBy               INT      = NULL,
@IsSymptomsVisible       BIT      = NULL,
@Comments				 varchar(2000)=NULL,
@CompanyID               TINYINT  = NULL
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             DECLARE @ID INT;
		   DECLARE @CommentsID INT = 0
             IF(@EmployeeRemoteDetailsID = 0
                OR NOT EXISTS
               (
                   SELECT 1
                   FROM EmploymentRemoteDetails
                   WHERE EmployeeRemoteDetailsID = @EmployeeRemoteDetailsID
               ))
                 BEGIN
                     INSERT INTO [dbo].[EmploymentRemoteDetails]
                     ([EmploymentOATXNID],
                      [IsRemote],
                      [RemoteStartDate],
                      [RemoteEndDate],
                      [IsEssential],
                      [IsRequiredOffSite],
                      [IsSymptomsVisible],
                      [CreatedOrModifiedDate],
                      [CreatedBy],
                      [CompanyID]
                     )
                     VALUES
                     (@EmploymentOAtxnID,
                      @IsRemote,
                      @RemoteStartDate,
                      @RemoteEndDate,
                      @IsEssential,
                      @IsRequiredOffSite,
                      @IsSymptomsVisible,
                      @CreatedDate,
                      @CreatedBy,
                      @CompanyID
                     );
                     SET @ID = IDENT_CURRENT('EmploymentRemoteDetails');
				 IF(@ID > 0)
				 BEGIN
				    EXEC Beta_usp_Get_EmploymentRemoteDetails_Notification_User @ID,@CompanyID
				    --DECLARE @comentTable table (CommentID INT)
				    --INSERT INTO @comentTable  
				    --EXEC Beta_usp_IU_EmployeeRemoteDetailsComments @EmploymentOAtxnID,@Comments,@CreatedDate,@CreatedBy,@CompanyID

				    --SET @CommentsID =(SELECT TOP 1 CommentID FROM @comentTable)
				    --IF(@CommentsID > 0)
				    --BEGIN

				    --EXEC Beta_usp_Get_EmploymentRemoteDetails_Notification_User @ID,@CompanyID
				    --END
				 END
                 END;
             ELSE
                 BEGIN
                     UPDATE [dbo].[EmploymentRemoteDetails]
                       SET
                           [EmploymentOATXNID] = @EmploymentOAtxnID,
                           [IsRemote] = @IsRemote,
                           [RemoteStartDate] = @RemoteStartDate,
                           [RemoteEndDate] = @RemoteEndDate,
                           [IsEssential] = @IsEssential,
                           [IsRequiredOffSite] = @IsRequiredOffSite,
                           [IsSymptomsVisible] = @IsSymptomsVisible,
                           [CreatedOrModifiedDate] = GETDATE(),
                           [CreatedBy] = @CreatedBy
                     WHERE EmployeeRemoteDetailsID = @EmployeeRemoteDetailsID
                           AND CompanyID = @CompanyID;
					  SET @ID=@EmployeeRemoteDetailsID
					   IF(@ID > 0)
				 BEGIN
				   
				    EXEC @CommentsID = Beta_usp_IU_EmployeeRemoteDetailsComments @EmploymentOAtxnID,@Comments,@CreatedDate,@CreatedBy,@CompanyID

				  END
					  
                 END;
             SELECT @ID;
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

