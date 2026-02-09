CREATE PROCEDURE [Beta_Usp_Career_GeAll_SendCampaignEmailDetails]
@CampaignID INT=0
AS
BEGIN
    BEGIN TRY
        SET NOCOUNT ON;
        SELECT CCT.CampaignContactID,
               CM.ContactID,
               CM.FirstName,
               CM.LastName,
               CM.Email,
               CM.Mobile,
               CCT.CampaignID
        FROM   CampaignContactTxn AS CCT WITH (NOLOCK)
               INNER JOIN
               ContactMaster AS CM WITH (NOLOCK)
               ON CM.ContactID = CCT.ContactID
        WHERE  CCT.IsActive = 1
               AND CCT.CampaignID = @CampaignID;
        SELECT CampaignID,
               CampaignName,
               CampaignSubject,
               CampaignBody
        FROM   CampaignMaster WITH (NOLOCK)
        WHERE  IsActive = 1
               AND CampaignID = @CampaignID;
        SELECT CCT.ContactColumnID,
               CCT.ContactListID,
               '##' + CCT.ColumnName + '##' AS ColumnName,
               CCT.ColumnField,
               CCVT.ColumnValue,
               CCVT.ContactID,
               CC.CampaignID
        FROM   ContactColumnTxn AS CCT WITH (NOLOCK)
               INNER JOIN
               ContactColumnValueTxn AS CCVT WITH (NOLOCK)
               ON CCVT.ContactColumnID = CCT.ContactColumnID
               INNER JOIN
               CampaignContactTxn AS CC WITH (NOLOCK)
               ON CC.ContactID = CCVT.ContactID
        WHERE  CCT.ContactListID IN (SELECT ContactListID
                                     FROM   CampaignContactListTxn
                                     WHERE  IsActive = 1
                                            AND CampaignID = @CampaignID)
               AND CC.IsActive = 1;
    END TRY
    BEGIN CATCH
        EXECUTE dbo.Usperrorhandling ;
    END CATCH
END

GO

