CREATE PROCEDURE [usp_RTN_Candidate_Login] 
/*
Author		:	Sandip Patel
Created ON.	:	29/11/2017
Description :	Candidate Login by email and password
Parameter	:	EXEC [usp_RTN_Candidate_Login] N'yy@uu.com',N'Rangam@123',0,'12345'
DECLARE 
*/
	   @Email NVARCHAR(255) = NULL, ---- 'toseefhusen@rangam.com', --N'itest@rg.co', 
	   @Pwd NVARCHAR(100) = NULL, ---'9990', --N'rangam@123' 
	   @SocialSiteID INT = 0
	  
AS
BEGIN
    BEGIN TRY
        SET NOCOUNT ON;
        --IF @Pwd IS NULL
        --   OR @Pwd = ''
        --    BEGIN
        --        SELECT * FROM dbo.UDF_GetSPStatusAndMessage(0, 70)--SELECT 70 AS MessageID;
        --        RETURN;
        --    END;
        --ELSE
        --    BEGIN
	   DECLARE @SSN NVARCHAR(100)= NULL;
	   IF @Pwd IS NOT NULL AND @Pwd <> ''
		   BEGIN
			 SET @SSN = @Pwd;
		   END

		  -- DECLARE @CandidateID INT = 0
		  -- DECLARE @CODE VARCHAR(500)=0 

		  -- SELECT @CandidateID = CandidateID
    --                FROM CandidateMaster cand WITH (nolock)
    --                WHERE cand.Email = @Email
		  --SELECT @CODE = LEFT(CAST(RAND()*1000000000+999999 AS INT),6)

		   




        --SET @Pwd = dbo.udf_EncryDecry(@Pwd, 1);
		SET @Pwd = @Pwd;
            --END;
        IF @Email IS NULL
           OR @Email = ''
            BEGIN
                --SELECT 107 AS MessageID;
			 SELECT * FROM dbo.UDF_GetSPStatusAndMessage(0, 107)
			 RETURN;
            END;
        ELSE
            BEGIN
                IF EXISTS
                (
                    SELECT 1
                    FROM CandidateMaster cand WITH (nolock)
                    WHERE cand.Email = @Email
                )
                    BEGIN
                        -- SELECT @Pwd
                        IF EXISTS
                        (
                            SELECT 1
                            FROM CandidateMaster cand WITH (nolock)
                            WHERE cand.Email = @Email
                                  AND (cand.Password = @Pwd OR 
							 (LEN(@SSN) = 4 AND RIGHT([dbo].udf_EncryDecry(cand.SSN,0), 4) = @SSN))
                        )
                            BEGIN
                                SELECT cand.CandidateID,
                                       cand.FirstName,
                                       cand.LastName,
                                       cand.MiddleName,
                                       cand.Email,
                                       cand.Mobile,
                                       cand.Work,
                                       CONVERT( VARCHAR, NULLIF(cand.ProfileUpdatedOn, ''), 101) AS 'ProfileUpdated',
							    CASE WHEN @SocialSiteID = 0 THEN 
									   CASE WHEN CAND.PASSWORD IS NULL THEN 1 ELSE 0 END 
								    ELSE
									   @SocialSiteID
								    END 
									   AS SocialSiteId,

							    NULL as ProfileUrl,
							    ISNULL(cr.ResumeID,0) ResumeID,
							    IsHired = (CASE WHEN Exists (Select 1 from vw_HiredCandidateList Where CandidateID = Cand.CandidateID) 
								           THEN 1 ELSE 0 END),
								IsTwoFactorON  = (CASE WHEN EXISTS (SELECT 1 FROM CandidateTwoFactorAuthentication CT WITH(NOLOCK) 
				                    WHERE CT.CandidateID = Cand.CandidateID AND CT.IsActivate = 1)THEN 1 ELSE 0 END) 

								
                               		    FROM CandidateMaster cand WITH (nolock)
								 LEFT JOIN CandidateResume CR WITH (nolock) ON CR.CandidateId = Cand.CandidateID
								 --LEFT JOIN CandidateTwoFactorAuthentication CFA WITH (nolock) ON CFA.CandidateId = Cand.CandidateID
								 --LEFT JOIN CandidateTokenTxn CTT WITH (nolock) ON CTT.CandidateId = CFA.CandidateID
                                WHERE --CTT.DeviceTokenID = @DeviceTokenID  
								   cand.Email = @Email
                                      AND (cand.Password = @Pwd OR 
								    (LEN(@SSN) = 4 AND RIGHT([dbo].udf_EncryDecry(cand.SSN,0), 4) = @SSN))
							   AND NOT EXISTS(SELECT 1 FROM CandidateFlag CFF WITH(NOLOCK) WHERE CFF.CandidateID = CAND.CandidateID AND CFF.FlagID IN (8,11,14,2))
 


						  SELECT * FROM dbo.UDF_GetSPStatusAndMessage(1, 205);
                            END;
                        ELSE
                            BEGIN
						  SELECT * FROM dbo.UDF_GetSPStatusAndMessage(0, 21)
                                --SELECT 21 AS MessageID;
                            END;
                    END;
                ELSE
                    BEGIN
					SELECT * FROM dbo.UDF_GetSPStatusAndMessage(0, 123)
                        --SELECT 123 AS MessageID;
                    END;
            END;
    


    END TRY
    BEGIN CATCH
        EXEC uspErrorHandling;
	   SELECT * FROM dbo.UDF_GetSPStatusAndMessage(0, 21)
        --SELECT 21 AS MessageID;
    END CATCH;
END;

GO

