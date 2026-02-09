
CREATE PROCEDURE [Beta_usp_IU_WithdrawMaster]
--Author		: Haresh Kyada
--Created On	: 11/28/2018
--Description	: [Beta_usp_IU_WithdrawMaster]
    
@WithdrawID INT=0
,@Withdrawcomment VARCHAR(MAX)=NULL
,@ReasonID INT=0
,@SelectionID INT=0
,@UserID INT=0
,@CompanyID TINYINT=0
AS
     BEGIN
         BEGIN TRY
             ---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
			 IF @ReasonID=0
				BEGIN
					SET @ReasonID=NULL
				END

             SET NOCOUNT ON;
             DECLARE @ID INT;
             DECLARE @MultipleSelectionID INT= 0;
             BEGIN TRAN;
             EXEC [dbo].[Beta_usp_IU_MultipleSelection]
				0,
				10, -- Withdraw Action Id
				@UserID,
				@SelectionID,
				@CompanyID,
				@MultipleSelectionID OUTPUT;
             
             IF(NOT EXISTS
               (
                   SELECT 1
                   FROM [dbo].WithdrawMaster WITH (NOLOCK)
                   WHERE MultipleSelectionID = @MultipleSelectionID AND CompanyID=@CompanyID
               ))
                BEGIN
                    INSERT INTO [dbo].[WithdrawMaster]
                    (WithdrawComment,
                     MultipleSelectionID,
					 ReasonID,
					 CompanyID 
                     )
                     VALUES
                     (@Withdrawcomment,
                      @MultipleSelectionID,
					  @ReasonID,
					  @CompanyID
                     );
                    SET @ID = IDENT_CURRENT('WithdrawMaster');
                END;
            ELSE
                BEGIN
                    UPDATE [dbo].[WithdrawMaster]
                      SET
                          WithdrawComment = @Withdrawcomment,ReasonID=@ReasonID,
                          MultipleSelectionID = @MultipleSelectionID
                    WHERE MultipleSelectionID = @MultipleSelectionID AND CompanyID=@CompanyID
                    SET @ID = @WithdrawID;
                END;
            
			EXEC [dbo].[Beta_usp_IU_SingleSelection]
					10, -- Withdraw Action Id
					@SelectionID,
					@CompanyID
             SELECT @ID;
             COMMIT TRAN;
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
             ROLLBACK TRAN;
         END CATCH;
     END;

GO

