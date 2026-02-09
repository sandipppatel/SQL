CREATE PROCEDURE [Beta_Usp_IU_SelectionUserLogTxn]	
/*
	Author		: Shailesh Desai
	Create date	: 26th Dec 2017 
	Description	: [Beta_Usp_IU_SelectionUserLogTxn]
	Parameters	: //Will provide you param soon		
*/

@SelectionID    INT     = 0,
@UserID         INT     = 0,
@ActionTaken    TINYINT = 0,
@HiringStatusID TINYINT = NULL, 
@CompanyID TINYINT=NULL
AS
BEGIN
	BEGIN TRY
		---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
        SET NOCOUNT ON;
        --DECLARE @ID INT

		IF @HiringStatusID = 0
			BEGIN
				SET @HiringStatusID = NULL
			END

        IF NOT EXISTS(
                 SELECT 1
                 FROM SelectionUserLogTxn SUL WITH (NOLOCK)
                      INNER JOIN
                 (
                     SELECT TOP 1 SelectionUserLogTxnID,
                                  SelectionID,
                                  UserID,
                                  ActionID,
                                  ActionTakenDate,
						    HiringStatusID
                     FROM SelectionUserLogTxn WITH (NOLOCK)
                     WHERE SelectionID = @SelectionID
                     ORDER BY SelectionUserLogTxnID DESC
                 ) X ON X.ActionID = SUL.ActionID
                        AND x.SelectionID = SUL.SelectionID
                        
                 WHERE SUL.SelectionID = @SelectionID
                       AND SUL.ActionID = @ActionTaken
				   AND SUL.HiringStatusID = @HiringStatusID
				   AND SUL.CompanyID=@CompanyID
                       
             )
             BEGIN
                    INSERT INTO [dbo].[SelectionUserLogTxn]
                    ([SelectionID],
                    [UserID],
                    [ActionID],
					[HiringStatusID],
                    [ActionTakenDate],
					[CompanyID]
                    )
                    VALUES
                    (@SelectionID,
                     @UserID,
                     @ActionTaken,
					 @HiringStatusID,
                     GETDATE(),
					 @CompanyID
                    );
			END;
		SET NOCOUNT OFF;
	END TRY
		BEGIN CATCH
			EXEC uspErrorHandling
		END CATCH;
     END;

GO

