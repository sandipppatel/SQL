
CREATE PROCEDURE[USP_SC_SupportProvider_IU_UserRequirementActivityTxn] 
-- =============================================
/*
Author		 :	Haresh Kyada
Created date :	02 JUNE 2023
Description  :	Insert Or update Support provider Requirement Activity
Parameter	 :	EXEC [USP_SC_SupportProvider_IU_UserRequirementActivityTxn] 6
*/
-- =============================================
@UserRequirementActivityTxnID INT=0,
@RequirementID INT= 0,
@UserID INT = 0,
@JobActivityTypeID INT=0
AS
    BEGIN
        BEGIN TRY
          SET NOCOUNT ON;
			IF(@UserRequirementActivityTxnID=0)
				BEGIN
					IF NOT EXISTS(SELECT 1 FROM UserRequirementActivityTxn WITH(NOLOCK) 
							WHERE UserID=@UserID 
							AND RequirementID=@RequirementID 
							AND JobActivityTypeID =@JobActivityTypeID)
						BEGIN
							INSERT INTO UserRequirementActivityTxn(
								UserID
								,RequirementID
								,JobActivityTypeID
								,JobActivityDate
								,CompanyID)
							VALUES(
								  @UserID
								  ,@RequirementID
								  ,@JobActivityTypeID
								  ,GETDATE(),
								  1)
							   select 1
						END
					ELSE
						BEGIN
							IF(@UserRequirementActivityTxnID=0 AND @JobActivityTypeID=2) -- save job update to unsave
								BEGIN
					
									DELETE FROM UserRequirementActivityTxn WHERE UserID=@UserID
										AND RequirementID=@RequirementID
										AND JobActivityTypeID=@JobActivityTypeID
									select 2
								END
						END
				END
			ELSE IF(@UserRequirementActivityTxnID>0 AND @JobActivityTypeID=2) -- save job update to unsave
				BEGIN
					
					DELETE FROM UserRequirementActivityTxn WHERE UserRequirementActivityTxnID =@UserRequirementActivityTxnID
					select 2
				END
			ELSE IF(@UserRequirementActivityTxnID>0 AND @JobActivityTypeID=4) -- view job
				BEGIN
					UPDATE UserRequirementActivityTxn 
						SET JobActivityDate=GETDATE()
					 WHERE UserRequirementActivityTxnID =@UserRequirementActivityTxnID
					select 1
				END					
        END TRY
        BEGIN CATCH
            EXEC uspErrorHandling;
			select -1
        END CATCH;
    END;

GO

