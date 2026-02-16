CMD:daftarucp(playerid, params[])
{
    new ucp[32], code[32];

    if(sscanf(params, "s[32]s[32]", ucp, code))
        return ShowTDN(playerid, NOTIFICATION_SYNTAX, "/daftarucp [name] [code]");

    if(!IsValidUCP(ucp))
        return ShowTDN(playerid, NOTIFICATION_ERROR, "Nama UCP tidak valid");

    UCP_CheckExists(playerid, ucp, code);
    return 1;
}

stock IsValidUCP(const name[])
{
    if(strlen(name) < 3 || strlen(name) > 20)
        return 0;

    for(new i; i < strlen(name); i++)
    {
        if(!(name[i] >= 'a' && name[i] <= 'z' ||
             name[i] >= 'A' && name[i] <= 'Z' ||
             name[i] >= '0' && name[i] <= '9'))
            return 0;
    }
    return 1;
}

stock UCP_CheckExists(playerid, const ucp[], const code[])
{
    new query[256];
    mysql_format(g_SQL, query, sizeof(query), "SELECT id FROM playerucp WHERE ucp='%e' LIMIT 1", ucp);
    mysql_tquery(g_SQL, query, "PriksaUCPList", "iss", playerid, ucp, code);
}

forward PriksaUCPList(playerid, ucp[], code[]);
public PriksaUCPList(playerid, ucp[], code[])
{
    if(cache_num_rows())
    {
        ShowTDN(playerid, NOTIFICATION_ERROR, "UCP sudah terdaftar.");
        return 1;
    }
    UCP_Insert(playerid, ucp, code);
    return 1;
}

stock UCP_Insert(playerid, const ucp[], const code[])
{
    new discordid[32];
    format(discordid, sizeof(discordid), "%d%d%d",
        random(9999), random(9999), random(9999));

    new query[512];
    mysql_format(g_SQL, query, sizeof(query), "INSERT INTO playerucp (ucp, verifycode, discordid, password, salt, extrac, reedem) VALUES ('%e','%e','%e','','',0,0)", ucp, code, discordid);
    mysql_tquery(g_SQL, query, "CheckDafarUCP", "iss", playerid, ucp, code);
}

forward CheckDafarUCP(playerid, ucp[], code[]);
public CheckDafarUCP(playerid, ucp[], code[])
{
    if(!cache_affected_rows())
    {
        ShowTDN(playerid, NOTIFICATION_ERROR, "Gagal membuat akun, silakan coba lagi.");
        return 1;
    }
    new msg[144];
    format(msg, sizeof(msg), "[UCP] Akun {1797EC}%s{F3F3F3} berhasil dibuat!", ucp);
    SendClientMessage(playerid, 0xFFFFFFFF, msg);
    format(msg, sizeof(msg), "[UCP] Code UCP anda: {41E433}%s", code);
    SendClientMessage(playerid, 0xFFFFFFFF, msg);
    return 1;
}
