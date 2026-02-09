
CREATE PROCEDURE [Beta_usp_IsExist_TalentPoolContact] 
/*
Author		:	Haresh Kyada
Created ON.	:	04/09/2021
*/
 @Email VARCHAR(255)=NULL,
 @TalentPoolContactID int=0
AS

BEGIN
  BEGIN TRY
    SET NOCOUNT ON
	
		--Declare @ID int=0
	
		Select top 1 TalentPoolContactID from TalentPoolContactMaster cand With (Nolock) 
		where Email =@Email and TalentPoolContactID<>@TalentPoolContactID

  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO

