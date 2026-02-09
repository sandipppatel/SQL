
CREATE PROCEDURE [Beta_usp_IU_SubmissionByUser]
	
/*
Author		: Haresh Kyada
Created On	: 01/06/2018
Description	: [Beta_usp_IU_SubmissionByUser]
Parameters	: EXEC  [dbo].[Beta_usp_IU_SubmissionByUser]				
*/

@UserID INT=0
,@SelectionID INT=0	
,@CompanyID TINYINT=0
AS
     BEGIN
         BEGIN TRY				
			DECLARE @MultipleSelectionID INT=0
			DECLARE @SubmissionID INT=0
            SELECT @MultipleSelectionID=MultipleSelectionID FROM MultipleSelection WITH (NOLOCK)
            WHERE SelectionID= @SelectionID AND CompanyID=@CompanyID AND ActionTaken=3  --Submisison action
            
			SELECT @SubmissionID=SubmissionID FROM SubmissionTXN WITH(NOLOCK)
				WHERE MultipleSelectionID=@MultipleSelectionID AND CompanyID=@CompanyID

			
			IF(@SubmissionID <> 0)
                 BEGIN
					IF(NOT EXISTS(SELECT 1 FROM [dbo].SubmissionByUser WITH (NOLOCK)
                               WHERE SubmissionID = @SubmissionID))
						BEGIN
							INSERT INTO [dbo].SubmissionByUser
							(UserId,submissionId,SubmissionDate,IsSubmitted,CompanyID)
                            VALUES
                            (@UserID,@SubmissionID,GETDATE(),0,@CompanyID);
							UPDATE MultipleSelection SET UserID=@UserID 
							WHERE MultipleSelectionID=@MultipleSelectionID AND CompanyID=@CompanyID
                        END;
					ELSE
						BEGIN
							UPDATE [dbo].SubmissionByUser
								SET
                                UserId = @UserID
                                WHERE submissionId = @SubmissionID AND CompanyID=@CompanyID;

							UPDATE MultipleSelection SET UserID=@UserID 
							WHERE MultipleSelectionID=@MultipleSelectionID AND CompanyID=@CompanyID
                        END;
                 END;


         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;             
         END CATCH;
     END;

GO

