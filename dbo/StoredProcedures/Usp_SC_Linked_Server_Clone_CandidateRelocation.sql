
CREATE PROCEDURE [dbo].[Usp_SC_Linked_Server_Clone_CandidateRelocation]
-- =============================================
-- Author:		Haresh Kyada
-- Create date: 7 DEC 2024
-- Description:	clone the candidate data
-- Date			Auther			Desc
-- 28 May'25	Haresh Kyada	check if condition logic with remove not exists with check exist only
-- =============================================
@LinkID AS UNIQUEIDENTIFIER = NULL,
@CRL_LinkID UNIQUEIDENTIFIER = NULL,
@CR_StateName VARCHAR(100)=NULL,
@CR_CityName VARCHAR(100)=NULL,
@CR_CityStateName VARCHAR(100)=NULL,
@CR_ZIPCode NVARCHAR(30)=NULL,
@CR_ZIPCodeCityName VARCHAR(100)=NULL,
@CR_ZIPCodeStateName VARCHAR(100)=NULL,
@CR_CountryName VARCHAR(100)=NULL,
@CompanyID INT =1  
AS
BEGIN
	SET NOCOUNT ON;
	BEGIN TRY
		DECLARE @CandidateID AS INT;
		DECLARE
			@CountryID INT=0,
			@StateID INT=0,
			@CityID INT=0,
			@ZipcodeID INT=0

		SELECT @CandidateID=CandidateID FROM CandidateMaster CM WITH(NOLOCK) WHERE LinkID=@LinkID  AND CompanyID=@CompanyID
		SELECT @CountryID=CountryID FROM CountryMaster WITH(NOLOCK) WHERE CountryName=@CR_CountryName
		SELECT @StateID=StateID FROM StateMaster WITH(NOLOCK) WHERE StateName=@CR_StateName	
		
		SELECT @CityID=cm.CityID FROM CityMaster cm WITH(NOLOCK) 
		INNER JOIN StateMaster sm WITH(NOLOCK) 
			ON SM.StateID=cm.StateID
		WHERE CityName=@CR_CityName AND sm.StateName=@CR_CityStateName	

		SELECT @ZipcodeID=ZM.ZIPCodeID FROM ZIPCodeMaster ZM WITH(NOLOCK)
		INNER JOIN CityMaster cm WITH(NOLOCK) 
			ON ZM.CityID=Cm.CityID
		INNER JOIN StateMaster sm WITH(NOLOCK) 
			ON SM.StateID=cm.StateID
		WHERE zm.ZIPCode=@CR_ZIPCode
			AND CityName=@CR_ZIPCodeCityName 
			AND sm.StateName=@CR_ZIPCodeStateName
		
		IF(@CountryID=0)
			BEGIN
				SET @CountryID=NULL
			END
		IF(@StateID=0)
			BEGIN
				SET @StateID=NULL
			END
		IF(@CityID=0)
			BEGIN
				SET @CityID=NULL
			END
		IF(@ZipcodeID=0)
			BEGIN
				SET @ZipcodeID=NULL
			END
		-- ================================================================================
		-- ================================================================================
		IF(@CandidateID>0)
			BEGIN
				IF (@CRL_LinkID IS NOT NULL)
					BEGIN
						IF  EXISTS (SELECT 1
							FROM CandidateRelocation WITH (NOLOCK)
							WHERE LinkID = @CRL_LinkID  AND CandidateID = @CandidateID)
							BEGIN
								UPDATE CandidateRelocation
								SET StateID = @StateID	
									,CityID= @CityID
									,ZIPCodeID= @ZipcodeID
									,CountryID= @CountryID	
								WHERE LinkID = @CRL_LinkID AND CandidateID = @CandidateID
							END;
						ELSE					
							BEGIN
							INSERT INTO CandidateRelocation				(StateID,CityID,ZIPCodeID,CountryID,CandidateID,LinkID)
								VALUES (@StateID,@CityID,@ZIPCodeID,@CountryID,@CandidateID,@CRL_LinkID );
								
							END;
					END;
			END		
	END TRY
	BEGIN CATCH		
		EXEC uspErrorHandling;
	END CATCH;
	SET NOCOUNT OFF;
END

GO

