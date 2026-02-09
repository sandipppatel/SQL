
CREATE PROCEDURE[usp_SC_SupportProvider_IU_CandidateAssignTxn] 
-- ============================================= 
-- Author		: Shilpa Kulkarni
-- Create date	: 12-Aug-2024 
-- Description	: Insert or Update Candidate assign for support provider users 
-- ============================================= 
@SupportProviderID int = 0, 
@CandidateID int = 0, 
@UserID INT=0, 
@Users TT_SC_GenericTypeTxn READONLY 
AS 
BEGIN 
	BEGIN TRY 
	SET NOCOUNT ON; 
		BEGIN 
			INSERT INTO SupportProviderCandidateAssignTxn 
					(CandidateID, 
					UserID, 
					CandidateAssignDate, 
					IsCandidateAssignActive, 
					CreatedBy, 
					CreatedDate, 
					ModifiedBy, 
					ModifiedDate, 
					SupportProviderID 
					) 
				SELECT  
					@CandidateID, 
					ID as UserID, 
					GETDATE(), 
					@UserID, 
					1, 
					GETDATE(), 
					@UserID, 
					GETDATE(), 
					@SupportProviderID
				FROM @Users where ID NOT IN(Select UserID FROM SupportProviderCandidateAssignTxn 
				WHERE  SupportProviderID=@SupportProviderID AND CandidateID=@CandidateID) 
			 
			UPDATE SupportProviderCandidateAssignTxn SET IsCandidateAssignActive=0 
				,ModifiedBy=@UserID 
				,ModifiedDate=GETDATE() 
			WHERE  SupportProviderID=@SupportProviderID AND CandidateID=@CandidateID 
			AND UserID NOT IN(select ID  FROM @Users) 
 
			UPDATE SupportProviderCandidateAssignTxn SET IsCandidateAssignActive=1 
				,ModifiedBy=@UserID 
				,ModifiedDate=GETDATE() 
			WHERE  SupportProviderID=@SupportProviderID AND CandidateID=@CandidateID 
			AND UserID  IN(select ID  FROM @Users) 
 
	select AssignUsers=ISNULL(STUFF((SELECT CONCAT(', ', DisplayUserName)  
					FROM SupportProviderCandidateAssignTxn CAT WITH(NOLOCK) 
					INNER JOIN UserMaster UM WITH(NOLOCK) 
						ON UM.UserID=CAT.UserID 
					WHERE CAT.SupportProviderID= @SupportProviderID
						AND IsCandidateAssignActive=1 -- assign is active then select 
						AND CandidateID=@CandidateID 
					FOR XML PATH('')), 1, 1, ''),'No one') 
	END	      
END TRY        
		BEGIN CATCH 
			EXEC dbo.uspErrorHandling  
END CATCH; 
END

GO

