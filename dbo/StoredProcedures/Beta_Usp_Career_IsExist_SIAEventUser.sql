

CREATE PROCEDURE [Beta_Usp_Career_IsExist_SIAEventUser] 
/*
Author		:	Apeksha Patel
Created ON.	:	29-Aug-2019
Description :	check whether candidate exist for same email or phone number other than provided candidateid
Parameter	:	exec [Beta_Usp_Career_IsExist_SIAEventUser] @CandidateID=1 --always provide either phone or email
			    exec [Beta_Usp_Career_IsExist_SIAEventUser] @Email=N'chowsonya@yahoo.com'
				exec [Beta_Usp_Career_IsExist_SIAEventUser]'7327546142',Null,870090
				exec [Beta_Usp_Career_IsExist_SIAEventUser] '','',0
				exec [Beta_Usp_Career_IsExist_SIAEventUser]'7327546142','tuna7@comcast.net',0
*/
 @Phone VARCHAR(15)=NULL,
 @Email VARCHAR(255)=NULL,
 @SIAEventContactMasterID INT=0
AS

BEGIN
  BEGIN TRY
    SET NOCOUNT ON
	
		--Declare @ID int=0
	
		Select top 1 SIAEventContactMasterID from SIAEventContactMaster sia With (Nolock) where 		
		(Email =CASE WHEN @Email<>'' AND @Email IS NOT NULL THEN @Email END
		OR
		Mobile=CASE WHEN @Phone<>'' AND @Phone IS NOT NULL THEN @Phone END
		)
		and
		SIAEventContactMasterID<>@SIAEventContactMasterID

		
  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO

