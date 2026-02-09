CREATE PROCEDURE [dbo].[Beta_usp_IU_Shortlisted]
--==============================================
--	Author		: Drashti Patel
--	Created On	: 27th Nov 2018

--Update History :-
------------------------------------------------------------------------------------------------------
--SrNo.                        UpdatedDate                    UpdatedBy                     Description
--1							   25-APR-2024					  Shailesh Desai				When Candidate Reject From Shorlisted Sending Email to Candidate CAB ID 10409
--2							   01-MAY-2024					  Brijesh				       Shortlisted rejected email not sending issue resolved
--==============================================

@ShortlistedID            INT          = 0,
@ShortlistedStatus        INT          = 0,
@ShortlistedStatusComment VARCHAR(MAX) = NULL,
@UserID                   INT          = 0,
@SelectionID              INT          = 0,
@CompanyID                TINYINT      = 0,
@ClientAccountTypeID      INT          = 0
AS
     BEGIN
         BEGIN TRY
             ---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
             SET NOCOUNT ON;
             DECLARE @ID INT;
             DECLARE @MultipleSelectionID INT= 0;
             BEGIN TRAN;
             EXEC [dbo].[Beta_usp_IU_MultipleSelection]
                  0,
                  4, -- Shortlisted Action Id
                  @UserID,
                  @SelectionID,
                  @CompanyID,
                  @MultipleSelectionID OUTPUT;
             IF(NOT EXISTS
               (
                   SELECT 1
                   FROM [dbo].[ShortlistedMaster] WITH (NOLOCK)
                   WHERE MultipleSelectionID = @MultipleSelectionID
               ))
                 BEGIN
                     INSERT INTO [dbo].[ShortlistedMaster]
                     (ShortlistedStatusComment,
                      ShortlistedStatus,
                      MultipleSelectionID,
                      CompanyID
                     )
                     VALUES
                     (@ShortlistedStatusComment,
                      @ShortlistedStatus,
                      @MultipleSelectionID,
                      @CompanyID
                     );
                     --SET @ID = IDENT_CURRENT('ShortlistedMaster');
                 END;
             ELSE
                 BEGIN
                     UPDATE [dbo].[ShortlistedMaster]
                       SET
                           ShortlistedStatusComment = @ShortlistedStatusComment,
                           ShortlistedStatus = @ShortlistedStatus,
                           MultipleSelectionID = @MultipleSelectionID
                     WHERE MultipleSelectionID = @MultipleSelectionID
                           AND CompanyID = @CompanyID;
                     --SET @ID = @ShortlistedID;
                 END;
             EXEC [dbo].[Beta_usp_IU_SingleSelection]
                  4, -- Shortlisted Action Id
                  @SelectionID,
                  @CompanyID;
             
             /*SELECT @ID;*/

             --select email body for Shortlisting email
             IF(@ShortlistedID = 0 and @ShortlistedStatus <> 1)
                 BEGIN
                     EXEC [Beta_usp_Shortlisted_EmailDetail_ToCandidate]
                          @UserID,
                          @SelectionID,
                          @CompanyID,
                          @ClientAccountTypeID;
                 END;
				 SET NOCOUNT OFF;
				 --============Starts Add Rejection Entry Here =========
				 IF(@ShortlistedStatus = 1)
					BEGIN
					DECLARE @RejID INT = 0;-- Use INSERT INTO ... EXEC to capture the SELECT output
					DECLARE @TempRej TABLE (ID INT);

					INSERT INTO @TempRej (ID)
					EXEC [dbo].[Beta_usp_IU_Rejected]
								0
								,@ShortlistedStatusComment
								,4
								,0
								,@UserID
								,@SelectionID
								,@CompanyID

						SET @RejID = (SELECT TOP 1 ID From @TempRej);

						EXEC [dbo].[Beta_usp_Get_Rejected_Notification_ToCandidate] 
								@SelectionID
								,@UserID
								,9
								,1
								,@RejID
								,@CompanyID
					END

				--============End Rejection Entry Here =========

             COMMIT TRAN;
             
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
             ROLLBACK TRAN;
         END CATCH;
     END;

GO

