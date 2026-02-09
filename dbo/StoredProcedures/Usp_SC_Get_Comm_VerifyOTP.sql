
CREATE PROCEDURE [Usp_SC_Get_Comm_VerifyOTP] 
-- =============================================
-- Author:		Aravindhan
-- Create date:	30-DEC-2022
-- Description:	To verify OTP for communitymember
-- EXEC command	: Exec [Usp_SC_Get_Comm_VerifyOTP] 9547,918248,0,1
-- =============================================
-- Add the parameters for the stored procedure here

--DECLARE
@CommunityMemberID  INT,
@VerificationCode   INT,
@CommunityGroupID int = 0,
@CommunityUserID int = 0 
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             IF EXISTS
             (
                 SELECT TOP 1 CommunityAppVerificationId
                 FROM CommunityAppVerification CM WITH (NOLOCK)
                 WHERE CommunityMemberID = @CommunityMemberID and EmailCode = @VerificationCode  AND (datediff(minute, EntryDate,GETDATE()) >=0 AND datediff(minute,EntryDate,GETDATE()) <=5)
             )
                 BEGIN
                     UPDATE CommunityAppVerification
                       SET
                           IsVerify = 1,
                           VerificationDate = GETDATE()
                     WHERE CommunityMemberID = @CommunityMemberID

              
                         SELECT *
                         FROM dbo.UDF_SC_GetSPStatusAndMessage(1, 392);
                         RETURN;
                     END;

					IF (@CommunityGroupID > 0)
				     BEGIN
		             IF  NOT EXISTS( select 1 from CommunityMemberGroup 
		                where 
		       CommunityGroupID = @CommunityGroupID and 
		       CommunityMemberID = @CommunityMemberID)
                 BEGIN
		           Insert Into CommunityMemberGroup
		             (CommunityGroupID,
	                  CommunityMemberID,
		              JoinedDate,
		        	  RemovedDate,
		              AddedBy,	
		              IsActive)
		          values
		              (@CommunityGroupID,
                      @CommunityMemberID,
		              GetDate(),
		        	  GetDate(),
		              @CommunityUserID,
		              1)
                 END
					 END;
			
		  ELSE IF EXISTS
             (
                 SELECT TOP 1 CommunityAppVerificationId
                 FROM CommunityAppVerification CM WITH (NOLOCK)
                 WHERE CommunityMemberID = @CommunityMemberID and EmailCode <> @VerificationCode 
				 --AND EntryDate >= GETDATE()
				 --AND (EntryDate >= GETDATE() and datediff(minute, EntryDate,GETDATE()) > 0 AND datediff(minute,EntryDate,GETDATE()) <=5)
             )
			 BEGIN
				  SELECT *
                     FROM dbo.UDF_SC_GetSPStatusAndMessage(2, 396);
					 RETURN;
			 END
		   ELSE IF EXISTS
             (
                 SELECT TOP 1 CommunityAppVerificationId
                 FROM CommunityAppVerification CM WITH (NOLOCK)
                 WHERE CommunityMemberID = @CommunityMemberID and EmailCode = @VerificationCode  AND (datediff(minute, EntryDate,GETDATE()) >5)
             )
              BEGIN
			   SELECT *
                     FROM dbo.UDF_SC_GetSPStatusAndMessage(2, 394);
					 RETURN;
			  END
             
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH			
             EXEC uspErrorHandling;
			  SELECT *
                     FROM dbo.UDF_SC_GetSPStatusAndMessage(2, 394);
					 RETURN;
         END CATCH;
     END;

GO

