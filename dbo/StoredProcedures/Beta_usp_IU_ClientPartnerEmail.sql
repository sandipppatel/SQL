




CREATE PROCEDURE [Beta_usp_IU_ClientPartnerEmail]
-- =============================================
--Author		: Haresh Kyada
--Created On	: 18/07/2016
--Description	: [Usp_IU_ClientPartner]
--Parameters	: exec usp_IU_ClientPartnerEmail  
-- =============================================
	@ClientPartnerEmailID int =null
	,@RequirementID int =NULL
	,@CompanyID TINYINT=NULL
AS
BEGIN
	BEGIN TRY
		---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON
		DECLARE @ClientID INT
		DECLARE @ClientPartnerID INT
		IF @ClientPartnerEmailID IS NULL OR @ClientPartnerEmailID=0
			BEGIN
				IF @RequirementID IS NOT NULL OR @RequirementID<>0
					BEGIN						
						SELECT @ClientID=ClientID  FROM RequirementMaster WITH(NOLOCK) WHERE RequirementID=@RequirementID
						
						DECLARE CurClientPartner CURSOR LOCAL  FOR 
						SELECT ClientPartnerID FROM  ClientPartner WHERE 
							ClientID=@ClientID AND IsActive=1
						
						OPEN CurClientPartner
						FETCH NEXT FROM CurClientPartner INTO @ClientPartnerID
						
						WHILE @@FETCH_STATUS=0
							BEGIN
								INSERT INTO ClientPartnerEmail(ClientPartnerID,RequirementID,CompanyID)
								VALUES (@ClientPartnerID,@RequirementID,@CompanyID)
								FETCH NEXT FROM CurClientPartner INTO @ClientPartnerID   
							END
						CLOSE CurClientPartner
						DEALLOCATE CurClientPartner
					END
			END
		
		ELSE
			BEGIN
				UPDATE ClientPartnerEmail SET IsMailSent=1 WHERE ClientPartnerEmailID=@ClientPartnerEmailID
			END
		SET NOCOUNT OFF
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

